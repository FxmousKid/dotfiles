local icons = require("core.icons")
local opt = vim.opt

local options = {
	clipboard = "unnamedplus",
	completeopt = { "menuone", "noselect" },
	fileencoding = "utf-8",
	ignorecase = true,
	mouse = "a",
	pumheight = 10,
	showmode = false,
	smartcase = true,
	splitbelow = true,
	splitright = true,
	swapfile = false,
	termguicolors = true,
	title = true,
	undofile = true,
	updatetime = 100,
	writebackup = false,
	tabstop = 4,
	softtabstop = 4,
	shiftwidth = 4,
	cursorline = true,
	number = true,
	signcolumn = "yes",
	wrap = false,
	scrolloff = 8,
	sidescrolloff = 8,
	ruler = false,
	laststatus = 3,
	fillchars = "eob: ",
	shell = "/bin/zsh",
	guifont = "JetBrains Mono Nerd Font",
	guicursor = {
		"n-v-c:block-Cursor/lCursor-blinkwait1000-blinkon100-blinkoff100",
		"i-ci:ver25-Cursor/lCursor-blinkwait1000-blinkon100-blinkoff100",
		"r:hor50-Cursor/lCursor-blinkwait100-blinkon100-blinkoff100",
	},
}
for k, v in pairs(options) do
	opt[k] = v
end
opt.spelllang:append("cjk")
opt.shortmess:append("c")
opt.shortmess:append("I")
opt.whichwrap:append("<,>,[,],h,l")

vim.filetype.add({ extension = { tex = "tex", zir = "zir" } })

-- 42 header identity
vim.g.user = "inazaria"
vim.g.mail = "inazaria@student.42.fr"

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
	severity_sort = true,
	float = {
		style = "minimal",
		border = "rounded",
		source = true,
		header = "",
		prefix = "",
	},
})
