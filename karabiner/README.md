# karabiner

Karabiner-Elements rules (macOS).

## Files

- `alacritty.json` — rules that only apply while Alacritty is focused.

## What it does

- Left Control + Return → maximize the Alacritty window (windowed, not fullscreen).
  That is the *post-swap* Control, i.e. the key physically marked Command: the
  swap manipulators below run first, so the chord sees what they produced.
- Swaps Left Command and Left Control inside Alacritty.

## Notes

macOS only. The maximize rule runs `$HOME/.dotfiles/alacritty/scripts/maximize-windowed`.
