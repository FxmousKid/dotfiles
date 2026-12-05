-- Neovim config: LunarVim's look, feel and keys on a plain Neovim 0.12 setup.
-- Load order mirrors LunarVim: options → keymaps → autocmds → plugins → user.

-- nvim-tree replaces netrw (must be set before any plugin loads).
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.mapleader = " "

-- JVM-based LSPs (kotlin-language-server, ..) resolve java via JAVA_HOME or
-- PATH; SDKMAN only exports those in interactive shells, so fill them in here
-- when the launching environment didn't.
local home = os.getenv("HOME")
local sdkman_java = (os.getenv("SDKMAN_DIR") or (home .. "/.sdkman")) .. "/candidates/java/current"
if not vim.env.JAVA_HOME and vim.fn.isdirectory(sdkman_java) == 1 then
	vim.env.JAVA_HOME = sdkman_java
	vim.env.PATH = sdkman_java .. "/bin:" .. vim.env.PATH
end

require("core.options")
require("core.keymaps")
require("core.autocmds")
require("core.lsp").setup()
require("core.lazy")

-- Personal keymaps and commands (moved from the LunarVim config).
require("keymaps")
require("custom_commands.FoldBlockComments")
require("custom_commands.GitDiffCommit")
require("custom_commands.QfDelete")

-- C snippets: registered on first Insert mode, when LuaSnip loads anyway.
vim.api.nvim_create_autocmd("InsertEnter", {
	once = true,
	callback = function() require("snippets.c") end,
})

-- Machine-local / private overrides (lua/local.lua, gitignored). Optional.
pcall(require, "local")
