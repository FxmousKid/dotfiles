# lvim

My LunarVim config. LunarVim provides the base (LSP, completion, telescope,
treesitter, which-key, dap); these files add to and tweak it.

Built on LunarVim 1.4 (Neovim 0.9). **Legacy:** the main editor is now
[`nvim`](../nvim/README.md), which carries this setup over to plain Neovim 0.12.
`lvim` still works, on its own Neovim 0.10.4 (zshrc's `lvim` function puts it
first on PATH).

## How it loads

`config.lua` is the entry point — it `require()`s everything else: options →
python LSP → keybinds → plugins → telescope/nvim-tree options → custom commands.
A `lua/local.lua` (gitignored) is loaded last if present, for machine-local or
private overrides.

Extra plugins load on demand, not at startup. Each loads on its command,
filetype or first `require` (see `lua/plugins.lua`) and runs its
`lua/user/<plugin>.lua` setup from its `config` at that moment. C snippets register
on the first Insert mode. Keymaps must not `require()` a plugin at the top of a
file (`kb_telescope.lua` requires telescope on first use).

Startup measured in the real UI (`--startuptime`): dashboard 210–375 ms →
88–130 ms, opening a file 250–500 ms → 144–163 ms (44 → 14 plugins on the
dashboard). C/C++/Python files also load cscope_maps + gutentags, and through
cscope's telescope picker, telescope. Typing latency in Insert mode equals bare
`nvim -u NONE` (see ../reports/termbench).

## Layout

- `config.lua` — entry point + core lvim settings.
- `lua/options.lua` — editor options (tabs = 4, lunar theme, transparent, cursor).
- `lua/plugins.lua` — extra plugins on top of LunarVim's defaults.
- `lua/keybinds.lua` → `lua/keymaps/` — keybindings, split by topic.
- `lua/user/` — per-plugin setup (telescope, nvim-tree, neogen, clangd, cscope,
  remote-sshfs, ts-autotag, python LSP).
- `lua/custom_commands/` — hand-written commands, each with a `.md` doc.
- `lua/snippets/` — LuaSnip snippets.
- `ftplugin/` — per-language settings + LSP (C, Java, sh, lua, tex, web).

## Keys

Two leaders:

- `Space` — LunarVim's default menus, plus `Space t…` for Telescope.
- `\` — personal maps: cscope (`\c…`), clangd (`\l…`), Java (`\C…`), hex (`\h…`),
  markdown (`\-`, `\mp…`), copilot (`\a…`), docs (`\l`), and the git-diff review
  flow (`\s`, `\x`, `\gd`, `\gg`).

## Custom commands

- `:FoldBlockComments` — fold every multi-line block comment.
- `:GitSetBase <commit>` + `:DiffBase` (`\gd`) — review changes against a base commit.
- `:QfDelete` — delete the quickfix entry under the cursor.

## Per-machine / private

Put machine-specific or private settings in `lua/local.lua` (gitignored, loaded
if present). The 42-header identity (`vim.g.user` / `vim.g.mail`) is set in the
42-header plugin block in `plugins.lua`.

## Notes

- `lazy-lock.json` is gitignored, so plugin versions aren't pinned across
  machines — track it if you ever want fully reproducible installs.
- The installer provisions the language servers this config starts: clangd
  from the system package manager, plus pyright, Bash, Lua, JDTLS and Kotlin
  through Mason. SDKMAN installs and owns the pinned Temurin JDK 21 used by the
  JVM-based servers. LunarVim reads SDKMAN's `candidates/java/current`, while
  the Kotlin filetype config selects an installed SDKMAN Java 21 candidate even
  if you later make another Java version your interactive default.
- CodeSnap's native generator builds with Clang. This is portable across the
  tested macOS/Ubuntu/Fedora hosts and avoids a GCC 15 incompatibility in the
  plugin's bundled Oniguruma source.
