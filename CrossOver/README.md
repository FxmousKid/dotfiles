# CrossOver

CrossOver settings for a Retina Mac (macOS).

## Files

- `retina-100-percent.reg`: the three registry values the fix sets, to read or import.
- `retina-fix.sh`: applies them to a bottle (default `Steam`). `--status` shows
  the current values, `--undo` goes back to 200 %.

## Retina fix: High Resolution Mode at 100 % scaling

**Symptoms** (Path of Exile 2 through Steam, D3DMetal, MSync, High Resolution Mode on):

- After switching to another app and back, the mouse only reaches the top-left
  quarter of the screen.
- In windowed mode, the picture fills only the top-left quarter of the window.
- In fullscreen, the second display goes black, and the game can't be used as a
  normal window.

**Cause:** ticking High Resolution Mode sets `RetinaMode=y`, which already gives
programs real pixels. It also sets Windows scaling to 200 % (`LogPixels`=192).
A game that declares itself DPI-aware (the PoE2 exe says `PerMonitorV2`) then
applies that factor of 2 itself. `Client.txt` logs `[WINDOW] Dpi Scale = 2`.
Launch looks fine. But each time the game rebuilds its window (switching apps,
windowed mode), it halves sizes and mouse positions.

**Fix:** keep `RetinaMode=y` and set `LogPixels` to 96 (100 %).

```sh
~/.dotfiles/CrossOver/retina-fix.sh Steam
```

Then quit Steam fully (Steam > Exit) and start it again. `Client.txt` should now
log `[WINDOW] Dpi Scale = 1`.

**Side effect:** Steam's own window and text are half size. The game's menus
are unaffected, because PoE2 sizes them to the resolution.

## Notes

- Unticking and re-ticking High Resolution Mode in CrossOver writes 200 % again.
  Re-run the script afterwards.
- The bottle's settings from before the first fix are saved as
  `user.reg.before-dpi-fix` in `~/Library/Application Support/CrossOver/Bottles/Steam/`.
- The installer doesn't touch this: it is a per-bottle setting, applied by hand.
- Tested with CrossOver 26.3, macOS 27.2.1 and an Apple M5 Pro, December 2026.
