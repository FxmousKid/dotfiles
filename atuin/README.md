# atuin

Config for Atuin (shell history search).

## Files

- `config.toml` — full-screen UI, Enter runs the picked command, `vim-normal`
  keymap at startup, lunar-moon theme. Everything else is Atuin's default.
- [themes/](themes/README.md) — color themes.

## Notes

The shell hooks live in the shell configs (`eval "$(atuin init zsh)"`, same for bash).
Run `atuin config check` after editing to catch unrecognized settings.
