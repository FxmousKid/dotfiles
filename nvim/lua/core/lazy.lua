-- lazy.nvim: installs itself on first start, then loads lua/plugins/*.lua.
-- lazy-lock.json sits next to init.lua and is tracked in git.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = { { import = "plugins" } },
	install = { missing = true, colorscheme = { "lunar", "habamax" } },
	ui = { border = "rounded" },
	git = { timeout = 120 },
	change_detection = { notify = false },
	checker = { enabled = false },
	rocks = { enabled = false },
})
