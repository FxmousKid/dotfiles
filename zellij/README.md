# zellij

Zellij terminal multiplexer config. Requires zellij 0.46.1 or newer
(older versions add ~12 ms to every keystroke; see
[termbench](../reports/termbench/README.md)).

## Files

- `config.kdl` — keybinds, plugins, theme, layout, options.

## Subfolders

- [layouts](layouts/README.md) — custom layouts.
- [themes](themes/README.md) — theme files.
- [plugins](plugins/README.md) — local plugin binaries.
- [hooks](hooks/), [shell](shell/) — unused Claude session-resurrection hook and
  wrapper; nothing loads them.

## Highlights

- Theme tokyo-night, layout zj-minimal: a one-line zjstatus bar with mode and
  session on the left and centered tabs, no command widgets.
- Default keybindings are cleared; modes: `Ctrl p` pane, `Ctrl t` tab,
  `Ctrl n` resize, `Ctrl 1` move, `Ctrl s` session, `Ctrl b` tmux-style.
- `Ctrl t` `n` and `Ctrl b` `c` open new tabs with `zj-minimal` explicitly, so
  sessions that cached an older default layout still get the current bar. From the
  CLI, use `zellij action new-tab --layout zj-minimal`.
- `Alt m` toggles the MultiView dashboard (loaded on demand). Alacritty sends
  `Esc m` for it, because macOS Option otherwise types `µ`.
- Pane frames and startup tips off. Sessions are serialized with their pane
  viewport and 10k scrollback lines.
- Clipboard uses OSC52 (works on macOS, Linux and over SSH). Set `copy_command`
  only on a terminal without OSC52.
- Don't set `post_command_discovery_hook`: zellij runs it synchronously for every
  process on the machine and it blocks the PTY thread.
