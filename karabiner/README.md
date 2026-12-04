# karabiner

Karabiner-Elements rules (macOS).

## Files

- `alacritty.json` — rules that only apply while Alacritty is focused.

## What it does

- Left Control + Return → maximize the Alacritty window (windowed, not fullscreen).
  That is the *post-swap* Control, i.e. the key physically marked Command: the
  swap manipulators below run first, so the chord sees what they produced.
- Swaps Left Command and Left Control inside Alacritty.

## Setup on a new machine

`install.sh` links `alacritty.json` into Karabiner's
`assets/complex_modifications/`, which only makes the rule *available*. Two
steps stay manual:

1. Karabiner-Elements → Complex Modifications → Add rule → enable
   "Alacritty: swap Left Command/Control and add windowed maximize".
2. System Settings → Privacy & Security → Accessibility → add
   `~/.dotfiles/alacritty/scripts/maximize-windowed.bin`.

Step 2 is the one that looks like nothing is wrong: Karabiner holds that
permission itself but does not pass it to the processes it spawns, so the
shortcut fires, the script runs, and the window does not move. Testing the
script by hand cannot reproduce it either — a terminal-launched run borrows the
terminal's permission. The only evidence is in the log:

```sh
tail "${TMPDIR:-/tmp}/alacritty-windowed-maximize.log"
```

Importing in step 1 copies the rule into `karabiner.json`, so later edits to
`alacritty.json` do not reach a machine until it is imported again. Worth
diffing the two if a chord behaves differently from the committed rule.

## Notes

macOS only. The maximize rule runs `$HOME/.dotfiles/alacritty/scripts/maximize-windowed`.
Details of the script itself, including why the binary is built per machine, are
in [alacritty/scripts/](../alacritty/scripts/README.md).
