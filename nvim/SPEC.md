# Spec: LunarVim → plain Neovim 0.12 config

Status: decided 2026-12-05. Work in progress.

## Goal

Replace LunarVim 1.4 (unmaintained, pinned to Neovim 0.10) with a plain config in
`~/.dotfiles/nvim` that runs on Neovim 0.12.7 with up-to-date plugins. It must
**look and feel exactly like LunarVim does today**, plus your own config from
`~/.dotfiles/lvim`. What changes is under the hood only, unless a modern
replacement is chosen on purpose, and each of those is shown in the comparison
page.

Why LunarVim can't stay: on 0.12.7 its pinned nvim-treesitter (May 2024) errors
on the first redraw (`query_predicates.lua:80: attempt to call method 'parent'`),
checked in an isolated copy.

## What must not change (the feel)

These are taken from the running LunarVim and checked automatically (see
Verification), not from memory.

| Area | LunarVim today |
|---|---|
| Theme | `lunar` (lunar.nvim), transparent background, the same highlight groups for every group that's set |
| Cursor | your `guicursor`: block in Normal mode, 25% bar in Insert mode, 50% underline in Replace mode, blink 100 ms on and off after 1000 ms |
| Cursor line | `cursorline` on, LunarVim's CursorLine color |
| Speed | startup no slower than now (dashboard 88–130 ms, file 144–163 ms), typing latency equal to bare `nvim -u NONE` |
| Popups and animations | the same which-key popup layout and delay, cmp menu look, telescope layout, noice cmdline, toggleterm float, no extra animations |
| Font and colors | your terminal's font and colors, so Alacritty stays the source; `termguicolors` on |
| Options | every LunarVim default (`scrolloff=8`, `laststatus=3`, `signcolumn=yes`, `clipboard=unnamedplus`, `undofile`, `timeoutlen=1000`, `updatetime=100`, `pumheight=10`, no wrap, no swap…), plus your overrides (tabs = 4, `showcmd`) |
| Bars | lualine with LunarVim's sections and colors, bufferline with the same look, breadcrumbs (navic) in the winbar |
| Dashboard | alpha with LunarVim's logo and buttons |
| Keys | `Space` leader with LunarVim's full which-key menus, LunarVim's normal, insert and visual keymaps, and all of your `\` maps |
| Diagnostics | the same signs, virtual text, float border and severity sort |

## Architecture

```
nvim/                     -- ~/.config/nvim links here
  init.lua                -- options → keymaps → autocmds → lsp → lazy
  lua/core/               -- options, keymaps, autocmds, lsp, statusline, dashboard,
                          -- breadcrumbs, choices (one switch per "your choice" tab)
  lua/plugins/            -- one file per feature (ui, editor, lsp, completion, treesitter, dap, user)
  after/lsp/              -- per-server settings; after/ so they override nvim-lspconfig's lsp/
  lua/user/               -- your extra plugin setups, moved from lvim/lua/user
  ftplugin/, lua/snippets/, lua/custom_commands/  -- moved as is, with lvim.* calls ported
  lazy-lock.json          -- tracked in git, so versions are pinned
```

The plugin manager is lazy.nvim (decided): it keeps on-demand loading and `:Lazy profile`. vim.pack, which ships with 0.12, is still experimental and has no lazy-loading. It was
built as `NVIM_APPNAME=nvim-next` and became `nvim/` at the switch.

## Under the hood: required changes (LunarVim's old code can't run on 0.12)

| Layer | LunarVim | New |
|---|---|---|
| LSP | `lvim.lsp.manager`, nlsp-settings, LSP config files LunarVim generates, `lspconfig.X.setup()` | Neovim's built-in `vim.lsp.config()` / `vim.lsp.enable()`, with nvim-lspconfig only supplying the server definitions. `ftplugin/*` call one helper in place of `require("lvim.lsp...")` |
| Server installs | mason v1 + mason-lspconfig v1 (its server-name lookup tables) | mason v2 + mason-lspconfig v2 (`automatic_enable`, minus the servers you set up yourself: clangd, jdtls, pyright, ruff, lua_ls, bashls, kotlin) |
| Lua dev | neodev (end of life) | lazydev.nvim, which gives `vim.*` and plugin type info in Lua files |
| Treesitter | nvim-treesitter `master` + `.configs` | nvim-treesitter `main`: parser install + `vim.treesitter.start()` on FileType |
| Diagnostics signs | `sign_define` | `vim.diagnostic.config({ signs = { text = ... } })` |
| Deprecated APIs | `vim.loop`, `get_active_clients`, `tbl_flatten`... | the current APIs, with zero `:checkhealth vim.deprecated` warnings |
| LunarVim's framework | the `lvim` global, its config loader, logger, reload, installer | removed; plain Lua |

## Optional modern replacements (one comparison page each)

The first pass only takes the ones that are plug-and-play with LunarVim's
behavior. Each one gets a tab in the comparison page, and you keep or revert it.

| Old | Candidate | Notes |
|---|---|---|
| nvim-cmp + 5 sources | blink.cmp | same keys and menu style can be configured; faster fuzzy matching |
| Comment.nvim | Neovim's built-in `gc` + ts-comments | your custom `opleader` keys kept |
| none-ls | conform.nvim (format) + nvim-lint | only if you use none-ls sources, which you don't today, so it may just be dropped |
| project.nvim (archived) | maintained fork or `vim.fs.root` | `Space tp` keeps working |
| bigfile.nvim | snacks.bigfile | same thresholds |
| indent-blankline v2 | indent-blankline v3 | the same look |
| which-key v1 | which-key v3, `classic` preset | v3 is required: same menus, popup kept at the bottom like today |
| lir.nvim | dropped | nvim-tree is your explorer |

Kept as is: telescope, nvim-tree, gitsigns, toggleterm, bufferline, lualine,
alpha, dap + dap-ui, LuaSnip + friendly-snippets, schemastore, autopairs, noice,
and all your extra plugins.

## Verification (needed before the switch)

1. **Parity diff.** A script dumps options, keymaps (every mode, with
   descriptions), which-key menus, highlight groups, `guicursor`, autocmd groups
   and diagnostic config from LunarVim and from the new config. The diff must be
   empty, or every line must be explained (for example a modern replacement).
2. **Feature run, in real Alacritty windows.** C, C++, Python, Lua, sh, Java,
   Kotlin, TeX and markdown files. For each: LSP attaches (hover, go to
   definition, rename, format), treesitter highlights, completion pops up,
   snippets expand, telescope, nvim-tree, toggleterm, gitsigns, dap UI, and your
   `\` and `Space t` maps. `:messages` must be empty.
3. **Lua dev.** In Lua files, lazydev gives completion and no
   undefined-global warnings for `vim.*`.
4. **Speed.** Startup (`--startuptime`, 10 runs) and key → pixel latency with the
   termbench probe, against LunarVim.
5. **Health.** `:checkhealth` is clean for vim.deprecated, lsp, treesitter and lazy.

## Comparison page

One local HTML file in the repo only (`reports/nvim-migration/index.html`), a web app with one tab per
change. Each tab has:
- GIFs recorded from real windows, old and new side by side, showing completion,
  selection, go to definition and so on, depending on the change;
- a matrix of speed (measured), lines of config, plugin count, maintenance
  (last release, open issues, archived or not) and risk;
- a short explanation, plus a Keep old / Use new marker for your decision.

An overview tab sums up startup, latency and lines of code before and after.

## Rollout

1. Build and verify under `NVIM_APPNAME=nvim-next` with Neovim 0.12.7 from bob
   (installed next to 0.10.4).
2. You review the comparison page and choose per tab.
3. Switch (done 2026-12-05): the new config replaced `nvim/`, `bob use 0.12.7`,
   and `hosts/macm1.zsh` puts bob's proxy first on PATH. `lvim` is pinned to
   Neovim 0.10.4 by a shell function there until its future is decided. The
   LunarVim install stays on disk until you delete it. Data moved from
   `~/.local/{share,state}/nvim-next` and `~/.cache/nvim-next`; the old plain
   nvim's state and cache are in `*/nvim.plain-backup`.

## Side task: texpresso fork

`~/Releases/texpresso_fork` (fxmouskid/texpresso) has an uncommitted patch that
turns on TeX `shell-escape`, and origin has moved since. texpresso is a separate
binary, so the Neovim version doesn't affect it; texpresso.vim is tested in the
feature run. An agent brings the fork up to date, keeps the patch, builds it,
commits and pushes.

## Side task: codesnap.nvim fork

fxmouskid/codesnap.nvim merged upstream v2.1.1 (pushed). The fork's tab-width fix
was redone in Lua and the build command is unchanged. `lua/user/codesnap.lua` is
written in the v2 schema (the fork's v1 translation layer is gone); tabs still
render at each buffer's `tabstop`, or at `tab_size` if set. `CodeSnapSaveHighlight` is now
`CodeSnapHighlightSave`.

## Decisions

- Plugin manager: lazy.nvim.
- Comparison page: local file in the repo only.
- `lvim` command after the switch: to be discussed later.
- Completion: blink.cmp (nvim-cmp removed), drawn in nvim-cmp's colors.
- texpresso: update from origin and upstream, keep the shell-escape patch, test
  it, then commit and push to the fork's main without force-pushing.
- codesnap: merge upstream main, keep the fork's fixes, push.

## Status (2026-12-05)

Done and verified:
- Parity diff of options, keymaps and all highlight groups against LunarVim:
  every remaining difference is a Neovim 0.12 default or listed in the report's
  "Parity fixes" tab.
- LSP attaches on Lua, C, Python, sh, TeX, Kotlin and Java; Markdown gets none,
  as before. lazydev: hover on `vim.api.*` shows the full signature, no warnings.
- Real-window recordings, old and new, of dashboard, completion, LSP, which-key,
  comments, indent guides, lazydev, Telescope and nvim-tree; parity fixes found
  in them are applied.
- Startup: dashboard 184 → 95 ms, C file 357 → 286 ms (median of 5).

Not yet checked:
- Key → pixel latency with the termbench probe (Alacritty 0.17 lost its
  screen-recording permission; startup was measured instead).
- DAP UI, toggleterm, `\` and `Space t` maps, snippet expansion and rename/format
  in a real window.
- `:checkhealth` beyond vim.deprecated: 15 plugins still call the table form of
  `vim.validate`, which only `:checkhealth` reports.

Known constraints:
- jdtls stays at 1.57 (copied from LunarVim's Mason): 1.63 (the current one) needs Java 25.
- ocaml-lsp was copied from LunarVim's Mason: Mason can't build it while
  `opam init` hasn't been run.
- cscope isn't installed, so gutentags reports "cscope job failed" (same in LunarVim).
