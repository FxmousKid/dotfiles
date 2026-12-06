# nvim

My main editor: a plain Neovim 0.12 config (lazy.nvim, the built-in LSP
client, blink.cmp) with LunarVim's look, keys and menus. `~/.config/nvim`
links here.

## Files

- `init.lua` — options → keymaps → autocmds → LSP → lazy.nvim → personal maps and commands.
- `lua/core/` — options, keymaps, autocmds, LSP setup, statusline, dashboard, breadcrumbs, terminals.
- `lua/plugins/` — plugin specs, one file per area (ui, editor, lsp, completion, treesitter, dap, user).
- `lua/user/` — setups for the extra plugins in `plugins/user.lua`.
- `after/lsp/` — per-server settings (under `after/` so they win over nvim-lspconfig's).
- `ftplugin/`, `lua/snippets/`, `lua/custom_commands/`, `lua/keymaps/` — per-filetype settings, snippets, commands, `\` maps.
- `lazy-lock.json` — pinned plugin versions (`:Lazy update` moves them).
- `lua/local.lua` — optional, git-ignored machine-local settings.

## Keys

- `Space` — LunarVim's menus (which-key), plus `Space t…` for Telescope.
- `\` — personal maps (`lua/keymaps/`).
- `Space /` or `gcc` / `gbc` — comment a line (Comment.nvim).

## Setup

- Neovim comes from bob: `bob use 0.12.7`. The binary lands in
  `~/Releases/nvim/nvim-bin` (see [bob/](../bob/README.md)), which `zsh/zshenv` puts on PATH.
- `$EDITOR` is `nvim`; Lazygit and Yazi open files with it.
- Language servers come from Mason (`:Mason`) and start on their filetypes.
- C/C++ debugging needs codelldb: `:MasonInstall codelldb`.
- `lvim` (LunarVim, [../lvim](../lvim/)) is kept as a legacy editor on Neovim 0.10.4.

## Known constraints

- jdtls stays at 1.57: 1.63 needs Java 25.
- ocaml-lsp was copied in by hand: Mason can't build it until `opam init` has run.
- codesnap.nvim is the fxmouskid fork, configured in its v2 format
  (`lua/user/codesnap.lua`). Tabs render at each buffer's `tabstop`. Its native
  generator needs cargo, and the build can exceed lazy's timeout on a slow machine.
- Not yet checked in a real window: DAP UI, snippet expansion, rename/format.
- About 15 plugins still use the old `vim.validate` form; only `:checkhealth` reports it.

The LunarVim → Neovim migration (decisions, side-by-side recordings) is in
git history and `reports/nvim-migration/`.
