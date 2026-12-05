-- LunarVim's "lvim" lualine style and its components.
local icons = require("core.icons")
local colors = {
	bg = "#202328", fg = "#bbc2cf", yellow = "#ECBE7B", cyan = "#008080", darkblue = "#081633",
	green = "#98be65", orange = "#FF8800", violet = "#a9a1e1", magenta = "#c678dd", blue = "#51afef", red = "#ec5f67",
}
local hide_in_width = function() return vim.o.columns > 100 end

local c = {}
c.mode = { function() return " " .. icons.ui.Target .. " " end, padding = { left = 0, right = 0 }, color = {} }
c.branch = {
	"b:gitsigns_head",
	icon = "%#SLGitIcon#" .. icons.git.Branch .. "%*" .. "%#SLBranchName#",
	color = { gui = "bold" },
}
c.diff = {
	"diff",
	source = function()
		local g = vim.b.gitsigns_status_dict
		if g then
			return { added = g.added, modified = g.changed, removed = g.removed }
		end
	end,
	symbols = { added = icons.git.LineAdded .. " ", modified = icons.git.LineModified .. " ", removed = icons.git.LineRemoved .. " " },
	padding = { left = 2, right = 1 },
	diff_color = { added = { fg = colors.green }, modified = { fg = colors.yellow }, removed = { fg = colors.red } },
}
c.python_env = {
	function()
		if vim.bo.filetype == "python" then
			local venv = os.getenv("CONDA_DEFAULT_ENV") or os.getenv("VIRTUAL_ENV")
			if venv then
				local py_icon = require("nvim-web-devicons").get_icon(".py")
				return string.format(" " .. py_icon .. " (%s)", venv:match("([^/]+)$") or venv)
			end
		end
		return ""
	end,
	color = { fg = colors.green },
	cond = hide_in_width,
}
c.diagnostics = {
	"diagnostics",
	sources = { "nvim_diagnostic" },
	symbols = {
		error = icons.diagnostics.BoldError .. " ",
		warn = icons.diagnostics.BoldWarning .. " ",
		info = icons.diagnostics.BoldInformation .. " ",
		hint = icons.diagnostics.BoldHint .. " ",
	},
}
c.lsp = {
	function()
		local clients = vim.lsp.get_clients({ bufnr = 0 })
		if #clients == 0 then
			return "LSP Inactive"
		end
		local names, copilot = {}, false
		for _, client in pairs(clients) do
			if client.name == "copilot" then
				copilot = true
			else
				table.insert(names, client.name)
			end
		end
		local s = string.format("[%s]", table.concat(names, ", "))
		if copilot then
			s = s .. "%#SLCopilot#" .. " " .. icons.git.Octoface .. "%*"
		end
		return s
	end,
	color = { gui = "bold" },
	cond = hide_in_width,
}
c.spaces = { function() return icons.ui.Tab .. " " .. vim.bo.shiftwidth end, padding = 1 }
c.filetype = { "filetype", padding = { left = 1, right = 1 } }
-- Screen column, as LunarVim's lualine showed (tabs count their width);
-- current lualine counts characters instead.
c.location = {
	function() return string.format("%3d:%-2d", vim.fn.line("."), vim.fn.virtcol(".")) end,
}
c.progress = { "progress", fmt = function() return "%P/%L" end, color = {} }

local sections = {
	lualine_a = { c.mode },
	lualine_b = { c.branch },
	lualine_c = { c.diff, c.python_env },
	lualine_x = { c.diagnostics, c.lsp, c.spaces, c.filetype },
	lualine_y = { c.location },
	lualine_z = { c.progress },
}

return {
	options = {
		theme = "auto",
		globalstatus = true,
		icons_enabled = true,
		component_separators = { left = "", right = "" },
		section_separators = { left = "", right = "" },
		disabled_filetypes = { statusline = { "alpha" } },
	},
	sections = sections,
	inactive_sections = vim.deepcopy(sections),
	tabline = {},
	extensions = {},
}
