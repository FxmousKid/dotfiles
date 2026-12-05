-- Look: lunar theme, status line, buffer tabs, dashboard, winbar, indent guides.
-- Same plugins and settings as LunarVim, on their current versions.
local icons = require("core.icons")

return {
	{
		"lunarvim/lunar.nvim",
		lazy = false,
		priority = 1000,
		config = function() vim.cmd.colorscheme("lunar") end,
	},

	{ "nvim-tree/nvim-web-devicons", lazy = true },

	{
		"nvim-lualine/lualine.nvim",
		event = "VimEnter",
		config = function()
			local opts = require("core.statusline")
			if pcall(require("lualine.utils.loader").load_theme, vim.g.colors_name) then
				opts.options.theme = vim.g.colors_name
			end
			require("lualine").setup(opts)
		end,
	},

	{
		"akinsho/bufferline.nvim",
		event = "User FileOpened",
		config = function()
			local function diagnostics_indicator(_, _, diagnostics)
				local symbols = { error = icons.diagnostics.Error, warning = icons.diagnostics.Warning, info = icons.diagnostics.Information }
				local result = {}
				for name, count in pairs(diagnostics) do
					if symbols[name] and count > 0 then
						table.insert(result, symbols[name] .. " " .. count)
					end
				end
				return table.concat(result, " ")
			end
			local function custom_filter(buf, buf_nums)
				local is_log = function(b) return vim.bo[b].filetype == "log" end
				if vim.tbl_isempty(vim.tbl_filter(is_log, buf_nums or {})) then
					return true
				end
				local tab_num, last_tab = vim.fn.tabpagenr(), vim.fn.tabpagenr("$")
				if last_tab == 1 then
					return true
				end
				return (tab_num == last_tab and is_log(buf)) or (tab_num ~= last_tab and not is_log(buf))
			end
			local offset = function(ft, text, pad) return { filetype = ft, text = text, highlight = "PanelHeading", padding = pad } end

			vim.opt.showtabline = 2
			require("bufferline").setup({
				highlights = { background = { italic = true }, buffer_selected = { bold = true } },
				options = {
					themable = true,
					show_duplicate_prefix = true,
					duplicates_across_groups = true,
					auto_toggle_bufferline = true,
					move_wraps_at_ends = false,
					groups = { items = {}, options = { toggle_hidden_on_enter = true } },
					mode = "buffers",
					numbers = "none",
					close_command = function(bufnr) require("core.bufkill").buf_kill("bd", bufnr, false) end,
					right_mouse_command = "vert sbuffer %d",
					left_mouse_command = "buffer %d",
					indicator = { icon = icons.ui.BoldLineLeft, style = "icon" },
					buffer_close_icon = icons.ui.Close,
					modified_icon = icons.ui.Circle,
					close_icon = icons.ui.BoldClose,
					left_trunc_marker = icons.ui.ArrowCircleLeft,
					right_trunc_marker = icons.ui.ArrowCircleRight,
					name_formatter = function(buf)
						if buf.name:match("%.md") then
							return vim.fn.fnamemodify(buf.name, ":t:r")
						end
					end,
					max_name_length = 18,
					max_prefix_length = 15,
					truncate_names = true,
					tab_size = 18,
					diagnostics = "nvim_lsp",
					diagnostics_update_in_insert = false,
					diagnostics_indicator = diagnostics_indicator,
					custom_filter = custom_filter,
					offsets = {
						offset("undotree", "Undotree", 1),
						offset("NvimTree", "Explorer", 1),
						offset("DiffviewFiles", "Diff View", 1),
						offset("flutterToolsOutline", "Flutter Outline"),
						offset("lazy", "Lazy", 1),
					},
					color_icons = true,
					show_buffer_icons = true,
					show_buffer_close_icons = true,
					show_close_icon = false,
					show_tab_indicators = true,
					persist_buffer_sort = true,
					separator_style = "thin",
					enforce_regular_tabs = false,
					always_show_bufferline = false,
					hover = { enabled = false, delay = 200, reveal = { "close" } },
					sort_by = "id",
				},
			})
		end,
	},

	{
		"goolord/alpha-nvim",
		event = "VimEnter",
		config = function() require("alpha").setup(require("core.dashboard").config()) end,
	},

	{
		"SmiteshP/nvim-navic",
		event = "User FileOpened",
		-- Breadcrumbs resize windows while attaching; skip them without a UI.
		cond = function() return #vim.api.nvim_list_uis() > 0 end,
		config = function() require("core.breadcrumbs").setup() end,
	},

	{
		-- v3 ("ibl"): same characters and scope line as LunarVim's v2 setup.
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		event = "User FileOpened",
		opts = {
			indent = { char = icons.ui.LineLeft, highlight = "IndentBlanklineChar" },
			-- lunar colors ibl's v2 groups; v3's own IblScope defaults to the dim
			-- indent color, which made the scope line invisible.
			scope = {
				char = icons.ui.LineLeft,
				show_start = false,
				show_end = false,
				highlight = "IndentBlanklineContextChar",
			},
			whitespace = { remove_blankline_trail = true },
			exclude = {
				buftypes = { "terminal", "nofile" },
				filetypes = { "help", "startify", "dashboard", "lazy", "neogitstatus", "NvimTree", "Trouble", "text" },
			},
		},
	},
}
