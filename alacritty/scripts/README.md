# alacritty / scripts

macOS helper that maximizes the focused window to fill its display without going
into native fullscreen. Karabiner runs it (see `karabiner/alacritty.json`).

## Files

- `maximize-windowed` — the shell entry point Karabiner calls. Builds the Swift
  source on first run, and again whenever the source, the CPU architecture or
  the macOS major version changes.
- `maximize-windowed.swift` — the Swift source.
- `maximize-windowed.bin` — the compiled binary. Built per machine and not
  committed (see below), but kept at this exact path.
- `maximize-windowed.stamp` — records the arch, macOS major version and source
  checksum the binary was built from. This is what decides a rebuild; mtimes
  cannot, because a fresh `git clone` stamps every file with the same checkout
  time, so `source -nt binary` reads false even for a binary from another
  machine.

## Usage

```sh
maximize-windowed                 # toggle maximize / restore (what Karabiner calls)
maximize-windowed --maximize      # force maximize
maximize-windowed --restore       # force restore
maximize-windowed --margin 12     # leave a 12pt gap around the window
maximize-windowed --dry-run       # print the decision, change nothing
```

`--margin` also reads `ALACRITTY_MAXIMIZE_MARGIN`. Set
`MAXIMIZE_WINDOWED_DEBUG=1` to log every invocation.

The log lives at `$TMPDIR/alacritty-windowed-maximize.log` and is trimmed once it
passes 256KB. Pre-maximize frames are remembered per window in
`$TMPDIR/alacritty-maximize-windowed.json`.

## Multi-display gotcha

The one thing to get right, and the reason this used to misbehave whenever an
external monitor was plugged in:

- Cocoa (`NSScreen`) measures from the **bottom-left of the primary display**,
  with +y going up.
- The Accessibility API measures from the **top-left of that same primary
  display**, with +y going down.

So the only correct conversion is:

```
axY = NSScreen.screens[0].frame.maxY - cocoaRect.maxY
```

Deriving that offset from the tallest screen instead works only while no display
is taller than the primary. A 1080pt external next to a 982pt laptop panel put
every window 98pt too low — on *both* screens — and made the "which display is
this window on?" test miss, so the window jumped back to the laptop.

`--dry-run` prints the screen it picked and the rect it computed, which is the
fastest way to check this after changing displays.

## Why the binary is not committed

A Swift binary carries the `minos` of the machine that built it. One built on
macOS 26 aborts in dyld on macOS 15 before `main()` ever runs:

```
dyld: Library not loaded: /usr/lib/swift/libswift_DarwinFoundation2.dylib
      (built for macOS 26.0 which is newer than running OS)
```

That exits 134, and Karabiner discards whatever the script prints — so the
keybind just silently does nothing. Committing the binary made every machine
inherit whichever one was built last, so each machine now builds its own.

The entry point also treats any launch failure as a reason to rebuild once and
retry, which covers a binary copied in by hand or a stamp that went missing.

## When the shortcut does nothing

Read the log — every failure lands there, including the ones Karabiner swallows:

```sh
tail -20 "${TMPDIR:-/tmp}/alacritty-windowed-maximize.log"
```

The two failures that have actually happened:

- `accessibility permission is required` — the binary has no grant of its own.
  See below; running it by hand will *not* reproduce this.
- `Library not loaded` / exit 134 — a binary built for a newer macOS. The next
  run rebuilds and heals itself.

## Accessibility permission

`maximize-windowed.bin` needs its own entry under System Settings → Privacy &
Security → Accessibility. Two things make this easy to misdiagnose:

- Run from a terminal it is trusted with no grant of its own, because macOS
  credits the request to the terminal — `org.alacritty` holds the permission.
  So testing by hand succeeds even while the keybind fails.
- Karabiner's helpers hold the permission too, but a process Karabiner spawns
  does not inherit it. Under Karabiner the binary is on its own, and without a
  grant exits 1 with `accessibility permission is required`.

The grant is tied to the binary, so a rebuild — a source edit, a macOS major
upgrade — means re-approving it. That is rare, and it is why the path never
moves.

## Notes

macOS only. Needs accessibility permission and the Xcode command line tools.
Karabiner runs `$HOME/.dotfiles/alacritty/scripts/maximize-windowed`.
