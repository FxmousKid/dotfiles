# bob

Config for Bob, the Neovim version manager.

## Files

- `config.json` — keeps Neovim downloads and installs under `$HOME/Releases/nvim`.

## Settings

- Downloads: `$HOME/Releases/nvim/v<version>/`; the active version's `nvim` is in
  `$HOME/Releases/nvim/nvim-bin`, which `zsh/zshenv` puts on PATH.
- Versions: 0.12.7 is the active one (the `nvim` config needs it); 0.10.4 is
  installed but not active, for LunarVim (`lvim`).
- `add_neovim_binary_to_path: false` — PATH is managed in `zsh/zshenv`. Without
  it, bob rewrites this file with expanded, machine-specific paths.
- Rollback limit: 3
- Source: github.com

## Notes

- On macOS, bob looks in `~/Library/Application Support/bob` and ignores
  `~/.config/bob`, so `zsh/zshenv` exports `BOB_CONFIG` pointing here.
- Switch versions with `bob use <version>`.
