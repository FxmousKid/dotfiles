-- LunarVim's default autocommands, transparent mode and your color overrides.
local au = vim.api.nvim_create_autocmd
local group = function(name) return vim.api.nvim_create_augroup(name, { clear = true }) end

local general = group("_general_settings")
au("TextYankPost", {
	group = general,
	desc = "Highlight text on yank",
	callback = function() vim.hl.on_yank({ higroup = "Search", timeout = 100 }) end,
})

au("FileType", { group = group("_hide_dap_repl"), pattern = "dap-repl", command = "set nobuflisted" })

local ft = group("_filetype_settings")
au("FileType", {
	group = ft,
	pattern = "lua",
	desc = "fix gf functionality inside .lua files",
	callback = function()
		vim.opt_local.include = [[\v<((do|load)file|require|reload)[^''"]*[''"]\zs[^''"]+]]
		vim.opt_local.includeexpr = "substitute(v:fname,'\\.','/','g')"
		vim.opt_local.suffixesadd:prepend(".lua")
		vim.opt_local.suffixesadd:prepend("init.lua")
		for _, path in pairs(vim.api.nvim_list_runtime_paths()) do
			vim.opt_local.path:append(path .. "/lua")
		end
	end,
})
au("FileType", {
	group = ft,
	pattern = "alpha",
	callback = function()
		vim.opt_local.buflisted = false
		-- lualine is disabled on the dashboard; LunarVim showed no bar there,
		-- current lualine leaves an empty grey one. Paint it as background.
		vim.opt_local.winhighlight = "StatusLine:Normal,StatusLineNC:Normal"
	end,
})
au("FileType", {
	group = ft,
	pattern = "lir",
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
	end,
})

au("FileType", {
	group = group("_buffer_mappings"),
	pattern = { "qf", "help", "man", "floaterm", "lspinfo", "lir", "lsp-installer", "null-ls-info", "tsplayground", "DressingSelect", "Jaq" },
	callback = function()
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = true })
		vim.opt_local.buflisted = false
	end,
})

au("VimResized", { group = group("_auto_resize"), command = "tabdo wincmd =" })

-- "User FileOpened" / "User DirOpened": the lazy-loading events LunarVim's
-- plugins hang off (taken from AstroNvim).
au("BufEnter", {
	group = group("_dir_opened"),
	nested = true,
	callback = function(args)
		local bufname = vim.api.nvim_buf_get_name(args.buf)
		if vim.fn.isdirectory(bufname) == 1 then
			vim.api.nvim_del_augroup_by_name("_dir_opened")
			vim.cmd("do User DirOpened")
			vim.api.nvim_exec_autocmds(args.event, { buffer = args.buf, data = args.data })
		end
	end,
})
au({ "BufRead", "BufWinEnter", "BufNewFile" }, {
	group = group("_file_opened"),
	nested = true,
	callback = function(args)
		local buftype = vim.api.nvim_get_option_value("buftype", { buf = args.buf })
		if not (vim.fn.expand("%") == "" or buftype == "nofile") then
			vim.api.nvim_del_augroup_by_name("_file_opened")
			vim.api.nvim_exec_autocmds("User", { pattern = "FileOpened" })
		end
	end,
})

-- Colors LunarVim adds on top of every colorscheme, then transparent mode
-- (lvim.transparent_window = true), then your diff colors.
au("ColorScheme", {
	group = group("_lvim_colorscheme"),
	callback = function()
		local get = function(name) return vim.api.nvim_get_hl(0, { name = name, link = false }) end
		local statusline, cursorline, normal = get("StatusLine"), get("CursorLine"), get("Normal")
		local set = vim.api.nvim_set_hl
		set(0, "CmpItemKindCopilot", { fg = "#6CC644" })
		set(0, "CmpItemKindTabnine", { fg = "#CA42F0" })
		set(0, "CmpItemKindCrate", { fg = "#F64D00" })
		set(0, "CmpItemKindEmoji", { fg = "#FDE030" })
		set(0, "SLCopilot", { fg = "#6CC644", bg = statusline.bg })
		set(0, "SLGitIcon", { fg = "#E8AB53", bg = cursorline.bg })
		set(0, "SLBranchName", { fg = normal.fg, bg = cursorline.bg })
		set(0, "SLSeparator", { fg = cursorline.bg, bg = statusline.bg })
		require("core.breadcrumbs").get_winbar()

		for _, name in ipairs({ "Normal", "SignColumn", "NormalNC", "TelescopeBorder", "NvimTreeNormal", "NvimTreeNormalNC", "EndOfBuffer", "MsgArea" }) do
			vim.cmd(string.format("highlight %s ctermbg=none guibg=none", name))
		end

		-- Softer backgrounds for diff
		set(0, "DiffAdd", { fg = "NONE", bg = "#193824" })
		set(0, "DiffChange", { fg = "NONE", bg = "#1b2838" })
		set(0, "DiffDelete", { fg = "#553333", bg = "#2a1717" })
		set(0, "DiffText", { fg = "NONE", bg = "#34485e", bold = true })
	end,
})
vim.opt.fillchars = "eob: "

-- :BufferKill (LunarVim command, used by <Space>c)
vim.api.nvim_create_user_command("BufferKill", function() require("core.bufkill").buf_kill("bd") end, { force = true })
