-- LunarVim's default options, then your overrides (from lvim/lua/options.lua
-- and lvim/config.lua). Undo history and shada live in Neovim's own state dir.
local icons = require("core.icons")
local opt = vim.opt

local defaults = {
	backup = false,
	clipboard = "unnamedplus",
	cmdheight = 1,
	completeopt = { "menuone", "noselect" },
	conceallevel = 0,
	fileencoding = "utf-8",
	foldmethod = "manual",
	foldexpr = "",
	hidden = true,
	hlsearch = true,
	ignorecase = true,
	mouse = "a",
	pumheight = 10,
	showmode = false,
	smartcase = true,
	splitbelow = true,
	splitright = true,
	swapfile = false,
	termguicolors = true,
	timeoutlen = 1000,
	title = true,
	undofile = true,
	updatetime = 100,
	writebackup = false,
	expandtab = true,
	shiftwidth = 2,
	tabstop = 2,
	cursorline = true,
	number = true,
	numberwidth = 4,
	signcolumn = "yes",
	wrap = false,
	scrolloff = 8,
	sidescrolloff = 8,
	showcmd = false,
	ruler = false,
	laststatus = 3,
}
for k, v in pairs(defaults) do
	opt[k] = v
end
opt.spelllang:append("cjk")
opt.shortmess:append("c")
opt.shortmess:append("I")
opt.whichwrap:append("<,>,[,],h,l")

vim.filetype.add({
	extension = { tex = "tex", zir = "zir", cr = "crystal" },
	pattern = { ["[jt]sconfig.*.json"] = "jsonc" },
})

-- Your overrides --------------------------------------------------------
opt.expandtab = false
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.showcmd = true
opt.incsearch = true
opt.shell = "/bin/zsh"
vim.o.guifont = "JetBrains Mono Nerd Font"

-- Blinking cursor: block in Normal, bar in Insert, underline in Replace.
opt.guicursor = {
	"n-v-c:block-Cursor/lCursor-blinkwait1000-blinkon100-blinkoff100",
	"i-ci:ver25-Cursor/lCursor-blinkwait1000-blinkon100-blinkoff100",
	"r:hor50-Cursor/lCursor-blinkwait100-blinkon100-blinkoff100",
}

-- 42 header identity
vim.g.user = "inazaria"
vim.g.mail = "inazaria@student.42.fr"

-- Diagnostics: LunarVim's config, with signs set the 0.10+ way (no sign_define).
local S = vim.diagnostic.severity
vim.diagnostic.config({
	signs = {
		text = {
			[S.ERROR] = icons.diagnostics.Error,
			[S.WARN] = icons.diagnostics.Warning,
			[S.HINT] = icons.diagnostics.Hint,
			[S.INFO] = icons.diagnostics.Information,
		},
		numhl = {
			[S.ERROR] = "DiagnosticSignError",
			[S.WARN] = "DiagnosticSignWarn",
			[S.HINT] = "DiagnosticSignHint",
			[S.INFO] = "DiagnosticSignInfo",
		},
	},
	virtual_text = true,
	update_in_insert = false,
	underline = true,
	severity_sort = true,
	float = {
		focusable = true,
		style = "minimal",
		border = "rounded",
		source = true,
		header = "",
		prefix = "",
	},
})
