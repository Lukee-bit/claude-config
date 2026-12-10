@echo off
setlocal
cd /d "%~dp0"
title claude-config update
rem Same unblock as Install.cmd so a ZIP download can re-run.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%~dp0.' -Recurse -File | Unblock-File" >nul 2>&1
where pwsh >nul 2>&1 || (echo PowerShell 7 is required. Double-click Install.cmd once first. & pause & exit /b 1)
rem Always run the updater from this folder so a double-click picks up the latest setup after pull.
rem Extra args are forwarded (e.g. -Only cursor,opencode -NoTools).
pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup\setup.ps1" -Update -Yes %*
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" echo Update finished with problems ^(exit %RC%^). Scroll up to see what failed.
if "%~1"=="" pause
exit /b %RC%
