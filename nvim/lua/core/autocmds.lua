local au = vim.api.nvim_create_autocmd
local group = function(name) return vim.api.nvim_create_augroup(name, { clear = true }) end

au("TextYankPost", {
	group = group("_general_settings"),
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
		-- lualine leaves an empty grey bar where it is disabled.
		vim.opt_local.winhighlight = "StatusLine:Normal,StatusLineNC:Normal"
	end,
})

au("FileType", {
	group = group("_buffer_mappings"),
	pattern = { "qf", "help", "man" },
	callback = function()
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = true })
		vim.opt_local.buflisted = false
	end,
})

au("VimResized", { group = group("_auto_resize"), command = "tabdo wincmd =" })

-- "User DirOpened" / "User FileOpened": lazy-loading events for plugins.
au("BufEnter", {
	group = group("_dir_opened"),
	nested = true,
	callback = function(args)
		if vim.fn.isdirectory(vim.api.nvim_buf_get_name(args.buf)) == 1 then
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
		if not (vim.fn.expand("%") == "" or vim.bo[args.buf].buftype == "nofile") then
			vim.api.nvim_del_augroup_by_name("_file_opened")
			vim.api.nvim_exec_autocmds("User", { pattern = "FileOpened" })
		end
	end,
})

au("ColorScheme", {
	group = group("_colorscheme_overrides"),
	callback = function()
		local get = function(name) return vim.api.nvim_get_hl(0, { name = name, link = false }) end
		local statusline, cursorline, normal = get("StatusLine"), get("CursorLine"), get("Normal")
		local set = vim.api.nvim_set_hl
		set(0, "SLCopilot", { fg = "#6CC644", bg = statusline.bg })
		set(0, "SLGitIcon", { fg = "#E8AB53", bg = cursorline.bg })
		set(0, "SLBranchName", { fg = normal.fg, bg = cursorline.bg })
		require("core.breadcrumbs").get_winbar()

		for _, name in ipairs({ "Normal", "SignColumn", "NormalNC", "TelescopeBorder", "NvimTreeNormal", "NvimTreeNormalNC", "EndOfBuffer", "MsgArea" }) do
			vim.cmd(string.format("highlight %s ctermbg=none guibg=none", name))
		end

		set(0, "DiffAdd", { fg = "NONE", bg = "#193824" })
		set(0, "DiffChange", { fg = "NONE", bg = "#1b2838" })
		set(0, "DiffDelete", { fg = "#553333", bg = "#2a1717" })
		set(0, "DiffText", { fg = "NONE", bg = "#34485e", bold = true })
	end,
})

vim.api.nvim_create_user_command("BufferKill", function() require("core.bufkill").buf_kill() end, {})
