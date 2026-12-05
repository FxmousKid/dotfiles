# nvim

LunarVim's look and keys as a native Neovim 0.12 config (lazy.nvim, built-in
LSP client, blink.cmp). `~/.config/nvim` links here.

## Files

- `init.lua` — options → keymaps → autocmds → LSP → lazy.nvim.
- `lua/core/` — options, keymaps, autocmds, LSP setup, statusline, dashboard, breadcrumbs, `choices.lua`.
- `lua/plugins/` — plugin specs, one file per area (ui, editor, lsp, completion, treesitter, dap, user).
- `lua/user/` — setups for your extra plugins (`plugins/user.lua`).
- `after/lsp/` — per-server settings (under `after/` so they win over nvim-lspconfig's).
- `ftplugin/`, `lua/snippets/`, `lua/custom_commands/`, `lua/keymaps/` — per-filetype settings, snippets, commands, maps.
- `lazy-lock.json` — pinned plugin versions.
- `SPEC.md` — the LunarVim migration: decisions and status.

## Notes

- Neovim comes from bob (`bob use <version>`); `hosts/macm1.zsh` puts it on PATH.
- `lvim` (LunarVim, `../lvim/`) still exists, pinned to Neovim 0.10.4.
- Old-vs-new comparison: `reports/nvim-migration/index.html`.
