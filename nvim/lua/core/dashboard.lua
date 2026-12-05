-- LunarVim's alpha dashboard: its logo, buttons and footer.
local icons = require("core.icons")
local M = {}

local banner = {
  "                ⢀⣀⣤⣤⣤⣶⣶⣶⣶⣶⣶⣤⣤⣤⣀⡀                ",
  "             ⣀⣤⣶⣿⠿⠟⠛⠉⠉⠉⠁⠈⠉⠉⠉⠛⠛⠿⣿⣷⣦⣀             ",
  "          ⢀⣤⣾⡿⠛⠉                ⠉⠛⢿⣷⣤⡀          ",
  "         ⣴⣿⡿⠃                      ⠙⠻⣿⣦         ",
  " ⢀⣠⣤⣤⣤⣤⣤⣾⣿⣉⣀⡀                        ⠙⢻⣷⡄       ",
  "⣼⠋⠁   ⢠⣿⡟ ⠉⠉⠉⠛⠛⠶⠶⣤⣄⣀    ⣀⣀      ⢠⣤⣤⡄   ⢻⣿⣆      ",
  "⢻⡄   ⢰⣿⡟        ⢠⣿⣿⣿⠉⠛⠲⣾⣿⣿⣷    ⢀⣾⣿⣿⠁    ⢻⣿⡆     ",
  " ⠹⣦⡀ ⣿⣿⠁        ⢸⣿⣿⡇   ⠻⣿⣿⠟⠳⠶⣤⣀⣸⣿⣿⠇      ⣿⣷     ",
  "   ⠙⢷⣿⡇         ⣸⣿⣿⠃          ⢸⣿⣿⢷⣤⡀     ⢸⣿⡆    ",
  "    ⢸⣿⠇         ⣿⣿⣿     ⣿⣿⣷  ⢠⣿⣿⡏ ⠈⠙⠳⢦⣄  ⠈⣿⡇    ",
  "    ⢸⣿⡆        ⢸⣿⣿⡇     ⣿⣿⣿ ⢀⣿⣿⡟      ⠈⠙⠷⣤⣿⡇    ",
  "    ⠘⣿⡇        ⣼⣿⣿⠁     ⣿⣿⣿ ⣼⣿⣿⠃         ⢸⣿⠷⣄⡀  ",
  "     ⣿⣿        ⣿⣿⡿      ⣿⣿⣿⢸⣿⣿⠃          ⣾⡿ ⠈⠻⣆ ",
  "     ⠸⣿⣧      ⢸⣿⣿⣇⣀⣀⣀⣀⣀⣀⣸⣿⣿⣿⣿⠇          ⣼⣿⠇   ⠘⣧",
  "      ⠹⣿⣧     ⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠏          ⣼⣿⠏    ⣠⡿",
  "       ⠘⢿⣷⣄   ⠉⠉⠉⠉⠉⠉⠉⠉⠉⠉⠉⠉⠉⠉         ⢠⣼⡿⠛⠛⠛⠛⠛⠛⠉ ",
  "         ⠻⣿⣦⣄                      ⣀⣴⣿⠟         ",
  "          ⠈⠛⢿⣶⣤⣀                ⣀⣤⣶⡿⠛⠁          ",
  "             ⠉⠻⢿⣿⣶⣤⣤⣀⣀⡀  ⢀⣀⣀⣠⣤⣶⣿⡿⠟⠋             ",
  "                ⠈⠉⠙⠛⠻⠿⠿⠿⠿⠿⠿⠟⠛⠋⠉⠁                ",
}

M.banner_small = {
  "  ⢀⣀                                                ⣰⣶   ⢀⣤⣄             ",
  "  ⢸⣿                                          ⣀⡀   ⣰⣿⠏   ⠘⠿⠟             ",
  "  ⣿⡟      ⣤⡄   ⣠⣤  ⢠⣤⣀⣤⣤⣤⡀   ⢀⣤⣤⣤⣤⡀   ⢠⣤⢀⣤⣤⣄  ⣿⣿  ⢰⣿⠏  ⣶⣶⣶⣶⡦   ⢠⣶⣦⣴⣦⣠⣴⣦⡀ ",
  " ⢠⣿⡇     ⢠⣿⠇   ⣿⡇  ⣿⡿⠉ ⠈⣿⣧  ⠰⠿⠋  ⢹⣿   ⣿⡿⠋ ⠹⠿  ⢻⣿⡇⢠⣿⡟   ⠈⠉⢹⣿⡇   ⢸⣿⡏⢹⣿⡏⢹⣿⡇ ",
  " ⢸⣿      ⢸⣿   ⢰⣿⠃ ⢠⣿⡇   ⣿⡇  ⣠⣴⡶⠶⠶⣿⣿  ⢠⣿⡇      ⢸⣿⣇⣿⡿      ⣿⣿⠁   ⣿⣿ ⣾⣿ ⣾⣿⠁ ",
  " ⣿⣟      ⢻⣿⡀ ⢀⣼⣿  ⢸⣿   ⢰⣿⠇ ⢰⣿⣇  ⣠⣿⡏  ⢸⣿       ⢸⣿⣿⣿⠁   ⣀⣀⣠⣿⣿⣀⡀ ⢠⣿⡟⢠⣿⡟⢀⣿⡿  ",
  " ⠛⠛⠛⠛⠛⠛⠁ ⠈⠛⠿⠟⠋⠛⠃  ⠛⠛   ⠘⠛   ⠙⠿⠿⠛⠙⠛⠃  ⠚⠛       ⠘⠿⠿⠃    ⠿⠿⠿⠿⠿⠿⠿ ⠸⠿⠇⠸⠿⠇⠸⠿⠇  ",
}

local function center(lines)
	-- alpha centers each line on its own; pad to equal width like LunarVim's
	-- text.align_center so the footer lines line up.
	local width = 0
	for _, l in ipairs(lines) do
		width = math.max(width, vim.fn.strdisplaywidth(l))
	end
	return vim.tbl_map(function(l)
		local pad = math.floor((width - vim.fn.strdisplaywidth(l)) / 2)
		return string.rep(" ", pad) .. l
	end, lines)
end

function M.config()
	local theme = require("alpha.themes.dashboard")
	local section = theme.section

	section.header.val = function()
		local alpha_wins = vim.tbl_filter(function(win)
			return vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "alpha"
		end, vim.api.nvim_list_wins())
		if #alpha_wins > 0 and vim.api.nvim_win_get_height(alpha_wins[#alpha_wins]) < 36 then
			return M.banner_small
		end
		return banner
	end
	section.header.opts = { position = "center", hl = "Label" }

	local entries = {
		{ "f", icons.ui.FindFile .. "  Find File", "<CMD>Telescope find_files<CR>" },
		{ "n", icons.ui.NewFile .. "  New File", "<CMD>ene!<CR>" },
		{ "p", icons.ui.Project .. "  Projects ", "<CMD>Telescope projects<CR>" },
		{ "r", icons.ui.History .. "  Recent files", ":Telescope oldfiles <CR>" },
		{ "t", icons.ui.FindText .. "  Find Text", "<CMD>Telescope live_grep<CR>" },
		{ "c", icons.ui.Gear .. "  Configuration", "<CMD>edit " .. vim.fn.stdpath("config") .. "/init.lua <CR>" },
		{ "q", icons.ui.Close .. "  Quit", "<CMD>quit<CR>" },
	}
	section.buttons.val = {}
	for _, e in ipairs(entries) do
		local b = theme.button(e[1], e[2], e[3])
		b.on_press = function()
			local key = vim.api.nvim_replace_termcodes(e[1]:gsub("%s", ""):gsub("SPC", "<leader>"), true, false, true)
			vim.api.nvim_feedkeys(key, "normal", false)
		end
		b.opts = vim.tbl_extend("force", b.opts, { hl_shortcut = "Include" })
		table.insert(section.buttons.val, b)
	end
	section.buttons.opts = { hl_shortcut = "Include", spacing = 1 }

	local version = vim.version()
	section.footer.val = center({ "", "neovim.io", string.format("v%d.%d.%d", version.major, version.minor, version.patch) })
	section.footer.opts = { position = "center", hl = "Number" }

	theme.config.opts = vim.tbl_extend("force", theme.config.opts, { autostart = true })
	return theme.config
end

return M
