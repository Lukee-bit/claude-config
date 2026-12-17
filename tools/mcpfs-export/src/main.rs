//! Portable replacement for the Linux-only FUSE mount: `export` materializes the MCP server's
//! virtual tree as real files in OUTDIR, and `invoke` (called by the exported tool scripts as
//! `"$driver" invoke "$0" ...`) reconnects to the server and runs the tool.
//!
//!   mcpfs-export export  <mcpfs mount args, with OUTDIR as the mount point>
//!   mcpfs-export invoke  TOOL_FILE [--pretty] [tool options]
//!
//! Shortcut: each `invoke` starts the server again, so servers with state between calls do not fit.
use std::ffi::{OsStr, OsString};
use std::fs;
use std::io::{self, Write};
use std::path::{Path, PathBuf};

use anyhow::{Context, Result, anyhow, bail};
use mcpfs_vfs::{FileKind, ROOT, ToolStatus, Vfs, parse_mount, tool_input};

const MANIFEST: &str = ".mcpfs-export.json";

#[tokio::main]
async fn main() {
    let args: Vec<OsString> = std::env::args_os().skip(1).collect();
    let code = match run(&args).await {
        Ok(true) => 0,
        Ok(false) => 1,
        Err(e) => {
            eprintln!("mcpfs-export: {e:#}");
            2
        }
    };
    std::process::exit(code);
}

async fn run(args: &[OsString]) -> Result<bool> {
    match args {
        [op, rest @ ..] if op == "export" => export(rest).await.map(|()| true),
        [op, file, rest @ ..] if op == "invoke" => invoke(Path::new(file), rest).await,
        [op, file, rest @ ..] if op == "search" => mcpfs_vfs::search_script(Path::new(file), rest),
        _ => bail!("usage: mcpfs-export export <SERVER_URI MOUNTPOINT [-- PROGRAM ARG...] | MOUNTPOINT --server NAME URI ...> | invoke TOOL_FILE [options]"),
    }
}

/// Windows cannot spawn `foo.cmd`/`foo.exe` by bare name from Rust, so resolve the program after `--`
/// through PATH and PATHEXT (npm and uv shims are `.cmd`). Unix already searches PATH.
fn resolve_program(args: &[OsString]) -> Vec<OsString> {
    let mut v = args.to_vec();
    if !cfg!(windows) {
        return v;
    }
    if let Some(i) = v.iter().position(|a| a == "--")
        && let Some(found) = v.get(i + 1).and_then(|p| which(p))
    {
        v[i + 1] = found.into_os_string();
    }
    v
}

fn which(prog: &OsStr) -> Option<PathBuf> {
    let name = prog.to_string_lossy();
    if name.contains(['/', '\\']) {
        return None;
    }
    let exts: Vec<String> = std::env::var("PATHEXT").unwrap_or_else(|_| ".COM;.EXE;.BAT;.CMD".into()).split(';').map(str::to_string).collect();
    for dir in std::env::split_paths(&std::env::var_os("PATH")?) {
        for ext in &exts {
            let cand = dir.join(format!("{name}{ext}"));
            if cand.is_file() {
                return Some(cand);
            }
        }
    }
    None
}

async fn export(args: &[OsString]) -> Result<()> {
    let args = &resolve_program(args);
    let (out, servers) = parse_mount(args)?;
    let out = out.to_path_buf();
    fs::create_dir_all(&out)?;
    let me = std::env::current_exe()?;
    let (vfs, sessions) = Vfs::connect(servers, &me, None).await?;
    let result = walk(&vfs, ROOT, &out).await;
    let _ = sessions.shutdown().await;
    result?;
    let strings: Vec<String> = args.iter().map(|a| a.to_string_lossy().into_owned()).collect();
    fs::write(out.join(MANIFEST), serde_json::to_vec(&serde_json::json!({ "args": strings }))?)?;
    Ok(())
}

async fn walk(vfs: &Vfs, ino: u64, dir: &Path) -> Result<()> {
    let entries: Vec<(String, u64, FileKind)> = vfs
        .readdir(ino, 0)
        .map_err(|e| anyhow!("readdir: {e:?}"))?
        .filter(|e| e.name != "." && e.name != "..")
        .map(|e| (e.name.to_string(), e.ino, e.kind))
        .collect();
    for (name, child, kind) in entries {
        let path = dir.join(&name);
        if matches!(kind, FileKind::Directory) {
            fs::create_dir_all(&path)?;
            Box::pin(walk(vfs, child, &path)).await?;
            continue;
        }
        // A listed resource may fail to read (the fixture has one on purpose): skip it, keep exporting.
        let opened = match vfs.open(child).await {
            Ok(o) => o,
            Err(e) => { eprintln!("mcpfs-export: skipped {name}: {e:?}"); continue; }
        };
        let mut bytes = Vec::new();
        loop {
            let chunk = vfs.read(child, opened.fh, bytes.len() as u64, 1 << 20).map_err(|e| anyhow!("read {name}: {e:?}"))?;
            let chunk = chunk.as_ref();
            if chunk.is_empty() { break; }
            bytes.extend_from_slice(chunk);
        }
        vfs.release(child, opened.fh);
        fs::write(&path, &bytes)?;
        #[cfg(unix)]
        if vfs.attr(child, None).map(|a| a.perm & 0o111 != 0).unwrap_or(false) {
            use std::os::unix::fs::PermissionsExt;
            fs::set_permissions(&path, fs::Permissions::from_mode(0o755))?;
        }
    }
    Ok(())
}

fn find_root(file: &Path) -> Result<(PathBuf, PathBuf)> {
    let abs = fs::canonicalize(file).context("tool file")?;
    let mut dir = abs.parent();
    while let Some(d) = dir {
        if d.join(MANIFEST).is_file() {
            return Ok((d.to_path_buf(), abs.strip_prefix(d)?.to_path_buf()));
        }
        dir = d.parent();
    }
    bail!("{} is not inside an mcpfs-export directory", file.display())
}

async fn invoke(file: &Path, rest: &[OsString]) -> Result<bool> {
    let (pretty, rest) = match rest {
        [flag, r @ ..] if flag == "--pretty" => (true, r),
        _ => (false, rest),
    };
    let (root, rel) = find_root(file)?;
    let manifest: serde_json::Value = serde_json::from_slice(&fs::read(root.join(MANIFEST))?)?;
    let saved: Vec<OsString> = manifest["args"].as_array().context("manifest")?.iter().filter_map(|v| v.as_str()).map(OsString::from).collect();
    let (_, servers) = parse_mount(&saved)?;
    let input = tool_input(rest)?;
    let arguments = match serde_json::from_slice::<serde_json::Value>(&input)? {
        serde_json::Value::Object(m) => m,
        _ => bail!("tool input must be a JSON object"),
    };
    let me = std::env::current_exe()?;
    let (vfs, sessions) = Vfs::connect(servers, &me, None).await?;
    let result = call(&vfs, &rel, arguments, pretty).await;
    let _ = sessions.shutdown().await;
    result
}

async fn call(vfs: &Vfs, rel: &Path, arguments: serde_json::Map<String, serde_json::Value>, pretty: bool) -> Result<bool> {
    let mut ino = ROOT;
    for part in rel.components() {
        ino = vfs.lookup(ino, part.as_os_str()).map_err(|e| anyhow!("lookup {part:?}: {e:?}"))?.ino;
    }
    let opened = vfs.open(ino).await.map_err(|e| anyhow!("open: {e:?}"))?;
    let out = vfs.invoke(ino, opened.fh, arguments).await.map_err(|e| anyhow!("invoke: {e:?}"))?;
    vfs.release(ino, opened.fh);
    let mut stdout = io::stdout().lock();
    match out.status {
        ToolStatus::Text => {
            let text: String = serde_json::from_slice(&out.bytes).context("text result")?;
            stdout.write_all(text.as_bytes())?;
            Ok(true)
        }
        status => {
            if pretty {
                serde_json::to_writer_pretty(&mut stdout, &serde_json::from_slice::<serde_json::Value>(&out.bytes)?)?;
            } else {
                stdout.write_all(&out.bytes)?;
            }
            stdout.write_all(b"\n")?;
            Ok(status != ToolStatus::Error)
        }
    }
}
