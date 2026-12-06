# alacritty / scripts

macOS helper that maximizes the focused window to fill its display without going
into native fullscreen. Karabiner runs it (see `karabiner/alacritty.json`).
Needs the Xcode command line tools and Accessibility permission.

## Files

- `maximize-windowed` — the entry point Karabiner calls
  (`$HOME/.dotfiles/alacritty/scripts/maximize-windowed`). Builds the Swift
  source when needed, then runs the binary.
- `maximize-windowed.swift` — the Swift source.
- `maximize-windowed.bin` — the compiled binary, built per machine and not
  committed: a Swift binary built on a newer macOS aborts in dyld on an older one.
- `maximize-windowed.stamp` — arch, macOS major version and source checksum of
  the build. A mismatch triggers a rebuild (mtimes can't, since a fresh clone
  gives every file the same time). A binary that fails to launch is also rebuilt
  once.

## Usage

```sh
maximize-windowed                 # toggle maximize / restore (what Karabiner calls)
maximize-windowed --maximize      # force maximize
maximize-windowed --restore       # force restore
maximize-windowed --margin 12     # leave a 12pt gap around the window
maximize-windowed --dry-run       # print the chosen screen and rect, change nothing
```

`--margin` also reads `ALACRITTY_MAXIMIZE_MARGIN`. Set
`MAXIMIZE_WINDOWED_DEBUG=1` to log every invocation.

Pre-maximize frames are remembered per window in
`$TMPDIR/alacritty-maximize-windowed.json`.

## Accessibility permission

`maximize-windowed.bin` needs its own entry under System Settings → Privacy &
Security → Accessibility. Re-approve it after a rebuild (source edit or macOS
major upgrade).

Running it from a terminal works without that grant, because macOS credits the
terminal; a process Karabiner spawns does not inherit Karabiner's grant. So a
hand test can pass while the keybind fails with
`accessibility permission is required`.

## When the shortcut does nothing

Karabiner discards the script's output; every failure is logged (trimmed past
256KB):

```sh
tail -20 "${TMPDIR:-/tmp}/alacritty-windowed-maximize.log"
```

## Multi-display coordinates

Cocoa (`NSScreen`) measures from the bottom-left of the **primary** display, +y
up; the Accessibility API from the top-left of that same display, +y down:

```
axY = NSScreen.screens[0].frame.maxY - cocoaRect.maxY
```

Using the tallest screen instead breaks as soon as a display is taller than the
primary.
