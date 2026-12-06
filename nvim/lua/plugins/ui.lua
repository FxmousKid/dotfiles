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
			local offset = function(ft, text) return { filetype = ft, text = text, highlight = "PanelHeading", padding = 1 } end

			vim.opt.showtabline = 2
			require("bufferline").setup({
				highlights = { background = { italic = true }, buffer_selected = { bold = true } },
				options = {
					close_command = function(bufnr) require("core.bufkill").buf_kill(bufnr) end,
					right_mouse_command = "vert sbuffer %d",
					buffer_close_icon = icons.ui.Close,
					modified_icon = icons.ui.Circle,
					name_formatter = function(buf)
						if buf.name:match("%.md") then
							return vim.fn.fnamemodify(buf.name, ":t:r")
						end
					end,
					diagnostics = "nvim_lsp",
					diagnostics_update_in_insert = false,
					diagnostics_indicator = diagnostics_indicator,
					custom_filter = custom_filter,
					offsets = { offset("NvimTree", "Explorer"), offset("lazy", "Lazy") },
					show_close_icon = false,
					always_show_bufferline = false,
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
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		event = "User FileOpened",
		opts = {
			indent = { char = icons.ui.LineLeft, highlight = "IndentBlanklineChar" },
			-- lunar only colors ibl's v2 groups.
			scope = {
				char = icons.ui.LineLeft,
				show_start = false,
				show_end = false,
				highlight = "IndentBlanklineContextChar",
			},
			exclude = { filetypes = { "lazy", "NvimTree", "text" } },
		},
	},
}
