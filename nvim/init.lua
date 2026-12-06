vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.mapleader = " "

-- SDKMAN exports JAVA_HOME only in interactive shells; JVM-based servers need it.
local sdkman_java = (os.getenv("SDKMAN_DIR") or (os.getenv("HOME") .. "/.sdkman")) .. "/candidates/java/current"
if not vim.env.JAVA_HOME and vim.fn.isdirectory(sdkman_java) == 1 then
	vim.env.JAVA_HOME = sdkman_java
	vim.env.PATH = sdkman_java .. "/bin:" .. vim.env.PATH
end

require("core.options")
require("core.keymaps")
require("core.autocmds")
require("core.lsp").setup()
require("core.lazy")

require("keymaps")
require("custom_commands.FoldBlockComments")
require("custom_commands.GitDiffCommit")
require("custom_commands.QfDelete")

vim.api.nvim_create_autocmd("InsertEnter", {
	once = true,
	callback = function() require("snippets.c") end,
})

-- Optional, git-ignored machine-local settings.
pcall(require, "local")
