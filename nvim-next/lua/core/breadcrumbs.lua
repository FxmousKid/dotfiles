-- LunarVim's winbar: file icon + name, then nvim-navic's code location.
local icons = require("core.icons")
local M = {}

M.exclude = {
	"help", "startify", "dashboard", "lazy", "neo-tree", "neogitstatus", "NvimTree", "Trouble", "alpha", "lir",
	"Outline", "spectre_panel", "toggleterm", "DressingSelect", "Jaq", "harpoon", "dap-repl", "dap-terminal",
	"dapui_console", "dapui_hover", "lab", "notify", "noice", "neotest-summary", "",
}

local function isempty(s) return s == nil or s == "" end

local function get_filename()
	local filename = vim.fn.expand("%:t")
	if isempty(filename) then
		return nil
	end
	local extension = vim.fn.expand("%:e")
	local ok, devicons = pcall(require, "nvim-web-devicons")
	local file_icon, hl_group = icons.kind.File, "Normal"
	if ok then
		local ic, hl = devicons.get_icon(filename, extension, { default = true })
		if not isempty(ic) then
			file_icon, hl_group = ic, hl
		end
	end
	local special = { dapui_breakpoints = icons.ui.Bug, dapui_stacks = icons.ui.Stacks, dapui_scopes = icons.ui.Scopes, dapui_watches = icons.ui.Watches }
	file_icon = special[vim.bo.filetype] or file_icon
	vim.api.nvim_set_hl(0, "Winbar", { fg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).fg })
	return " " .. "%#" .. hl_group .. "#" .. file_icon .. "%*" .. " " .. "%#Winbar#" .. filename .. "%*"
end

local function get_location()
	if not package.loaded["nvim-navic"] then
		return ""
	end
	local navic = require("nvim-navic")
	local ok, loc = pcall(navic.get_location, {})
	if not ok or not navic.is_available() or loc == "error" or isempty(loc) then
		return ""
	end
	return "%#NavicSeparator#" .. icons.ui.ChevronRight .. "%* " .. loc
end

function M.get_winbar()
	if not M.active or vim.tbl_contains(M.exclude, vim.bo.filetype) then
		return
	end
	local value = get_filename()
	local loc_added = false
	if not isempty(value) then
		local loc = get_location()
		value = value .. " " .. loc
		loc_added = not isempty(loc)
	end
	if not isempty(value) and vim.bo.modified then
		local mod = "%#LspCodeLens#" .. icons.ui.Circle .. "%*"
		value = loc_added and (value .. " " .. mod) or (value .. mod)
	end
	local num_tabs = #vim.api.nvim_list_tabpages()
	if num_tabs > 1 and not isempty(value) then
		value = value .. "%=" .. vim.api.nvim_tabpage_get_number(0) .. "/" .. num_tabs
	end
	pcall(vim.api.nvim_set_option_value, "winbar", value, { scope = "local" })
end

function M.setup()
	M.active = true
	local kinds = {}
	for k, v in pairs(icons.kind) do
		kinds[k] = v .. " "
	end
	require("nvim-navic").setup({
		icons = kinds,
		highlight = true,
		separator = " " .. icons.ui.ChevronRight .. " ",
		depth_limit = 0,
		depth_limit_indicator = "..",
	})
	vim.api.nvim_create_autocmd(
		{ "CursorHoldI", "CursorHold", "BufWinEnter", "BufFilePost", "InsertEnter", "BufWritePost", "TabClosed", "TabEnter" },
		{
			group = vim.api.nvim_create_augroup("_winbar", { clear = true }),
			callback = function()
				if not pcall(vim.api.nvim_buf_get_var, 0, "lsp_floating_window") then
					M.get_winbar()
				end
			end,
		}
	)
end

return M
