
## DXGI VRAM budget shrinks when other apps hold GPU memory

**Behavior:** The game's local budget went from 11033 MB at start to about 7200 MB in play because Perplexity's `llama-server.exe` (2.5 GB) and `dwm` (1.1 GB) hold dedicated VRAM. The game used 8.6-9.5 GB, so Streamline logged 4.5-5.8k "Exceeded VRAM budget" and DLSS frame generation dropped to about 1x (shown/presents 1.03).

**Workaround / Pattern:** Check `Get-Counter '\GPU Process Memory(*)\Dedicated Usage'` before a test; design the layer's card use for the shrunk budget. Pinning `VICTORY_SUBMIT_CORE_ALONE=1`, pipeline workers 2 and `VICTORY_THIN_THREADS=6` gave no gain on an i9-9900K.

**Confirmed by:** logs `victory-nvidia-play-20261130-083745-9888.log` and `...084831-16412.log` ("memory now: ... in use of a budget of 7200 MB").
