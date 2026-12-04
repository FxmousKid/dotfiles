# termbench — terminal latency, layer by layer

Measured on 2026-12-04: M1 with 8 GB of RAM, macOS 15.8, external 1080p/60 Hz
display, Alacritty 0.15.1, zsh 5.9.

## Tools

| Script | What it measures | How |
|---|---|---|
| `latprobe.swift` | **key → pixels on screen** (or Enter → output) | Sends real key events to a test Alacritty window and captures the composited screen (blur included) with ScreenCaptureKit at up to 240 fps. Reports the first displayed frame with new content. |
| `runcase.zsh` | runs `latprobe` on one stack | Opens a runner window (probe) and a maximized, focused test window. `MODE=enter` times Return on a typed `ls`. |
| `tpcase.zsh` + `tp.zsh` | **throughput**: time to push 20 MB of output | `cat` inside the test window. `cat` can only finish once the terminal has read nearly all of it. |
| `zlat.zsh` | keystroke → pty output, headless | zsh/zpty with no window: isolates zsh and zellij from rendering. |
| `zbench.zsh` | first prompt, command lag, input lag of your zsh | Headless pty. `zsh -f zbench.zsh 5`. |

Setup:
```sh
swiftc -O -parse-as-library latprobe.swift -o latprobe
seq 1 400000 | awk '{printf "%06d src/x.rs:%d: warning: unused variable `x_%d` some log text\n",$1,$1%997,$1}' | head -c 20000000 > big.txt
```
`tp.zsh` reads `big.txt`, which is too big to keep in git.

The probe needs Screen Recording and Accessibility permission for Alacritty. It
runs inside a newly opened Alacritty window, so the permission takes effect
without restarting your own window.

```sh
./runcase.zsh mine ~/.config/alacritty/alacritty.toml "" /bin/zsh -il
MODE=enter SAMPLES=30 ./runcase.zsh mine-enter ~/.config/alacritty/alacritty.toml "" zellij
./tpcase.zsh mine-tp ~/.config/alacritty/alacritty.toml "" $PWD/tp.zsh
```

## Results

Key → pixels (ms, 60 samples, median / p90):

| Stack | med | p90 |
|---|---|---|
| clean Alacritty + `zsh -f` | 33.6 | 36.2 |
| your Alacritty (opacity 0.7 + blur) + `zsh -f` | 33.6 | 35.4 |
| your Alacritty, opaque, no blur | 30.2 | 35.8 |
| your Alacritty + your zsh | 29.5 | 40.0 |
| + zellij 0.44.3 (clean config) | 42.9 | 47.5 |
| + zellij 0.46.1 (clean config) | 33.7 | 41.0 |
| your Alacritty + zellij 0.44.3 + your config/zsh (before) | 35.3 | 50.0 |
| your Alacritty + zellij 0.46.1 + your config/zsh (now) | 34.2 | 38.9 |

Headless, keystroke → pty output (no rendering):

| Layer | med |
|---|---|
| `zsh -f` | 0.05 ms |
| your zsh, before this work (atuin hint per key) | 40–70 ms for the hint |
| your zsh now | 1.3–1.7 ms |
| zellij 0.44.3 | +12.3 ms (fixed 10 ms render debounce, `REPAINT_DELAY_MS`) |
| zellij 0.46.1 | +5.4 ms (renders at once when output answers typed input) |

Enter → output (`ls` + new prompt): 27–36 ms median for every stack, the same
two-frame floor.

Throughput (20 MB): Alacritty 0.7–1.0 s; through zellij 0.8–1.4 s. Your zellij
config/layout is no slower than a clean one (checked with repeated runs).

Startup: Alacritty window → shell ~330 ms (1.45 s cold). zellij adds ~400 ms
(0.44.3) or ~200–450 ms (0.46.1). zsh to prompt: 80 ms.

## What this means

- **The floor is about two 60 Hz frames (~33 ms)**: Alacritty draws on the next
  display refresh, then the macOS compositor needs another. Blur and transparency
  are free (within noise), and so is your Alacritty config. Only a higher refresh
  rate display or a different terminal could lower the floor.
- zsh is now ~1.5 ms per key (was 40–70 ms for the hint), and zellij 0.46.1 is
  ~+0 at the pixel level. The rest of the time is the display.
- Hitches of 100–290 ms (the `max` column) appear in every stack, including
  clean ones. They come from the system, not the terminal: at measurement time
  4.5 GB of 5 GB swap was in use.
