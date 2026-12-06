local icons = require("core.icons")

return {
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		cmd = "WhichKey",
		config = function()
			local wk = require("which-key")
			wk.setup({
				delay = function() return vim.o.timeoutlen end,
				plugins = {
					marks = false,
					registers = false,
					presets = { operators = false, motions = false, text_objects = false, windows = false, nav = false, z = false, g = false },
				},
				icons = { separator = icons.ui.BoldArrowRight, group = icons.ui.Plus, mappings = false },
				win = { border = "single", padding = { 2, 2 } },
				layout = { width = { min = 20, max = 50 } },
				disable = { ft = { "TelescopePrompt" } },
				filter = function(mapping) return mapping.desc and mapping.desc ~= "" end,
			})
			wk.add(require("core.keymaps").groups)
			require("keymaps.common").flush_pending()
		end,
	},

	{
		"nvim-telescope/telescope.nvim",
		cmd = "Telescope",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
			"nvim-telescope/telescope-file-browser.nvim",
		},
		config = function()
			local actions = require("telescope.actions")
			local send_to_qf = function(...)
				actions.smart_send_to_qflist(...)
				actions.open_qflist(...)
			end
			local defaults = require("telescope.themes").get_dropdown({
				prompt_prefix = icons.ui.Telescope .. " ",
				selection_caret = icons.ui.Forward .. " ",
				vimgrep_arguments = { "rg", "--color=never", "--no-heading", "--with-filename", "--line-number", "--column", "--smart-case", "--hidden", "--glob=!.git/" },
				mappings = {
					i = {
						["<C-j>"] = actions.cycle_history_next,
						["<C-k>"] = actions.cycle_history_prev,
						["<C-q>"] = send_to_qf,
					},
					n = {
						["<C-n>"] = actions.move_selection_next,
						["<C-p>"] = actions.move_selection_previous,
						["<C-q>"] = send_to_qf,
					},
				},
				file_ignore_patterns = require("user.telescope"),
				path_display = { "smart" },
				winblend = 0,
				border = {},
				set_env = { COLORTERM = "truecolor" },
			})
			local telescope = require("telescope")
			telescope.setup({
				defaults = defaults,
				pickers = {
					find_files = { hidden = true },
					live_grep = { only_sort_text = true },
					grep_string = { only_sort_text = true },
					buffers = {
						initial_mode = "normal",
						mappings = { i = { ["<C-d>"] = actions.delete_buffer }, n = { ["dd"] = actions.delete_buffer } },
					},
					git_files = { hidden = true, show_untracked = true },
					colorscheme = { enable_preview = true },
				},
			})
			pcall(telescope.load_extension, "projects")
			pcall(telescope.load_extension, "file_browser")
			pcall(telescope.load_extension, "fzf")
		end,
	},

	{
		"nvim-tree/nvim-tree.lua",
		cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFocus", "NvimTreeFindFileToggle" },
		event = "User DirOpened",
		config = function()
			local function start_telescope(mode)
				local node = require("nvim-tree.api").tree.get_node_under_cursor()
				local abspath = node.link_to or node.absolute_path
				local basedir = node.nodes ~= nil and abspath or vim.fn.fnamemodify(abspath, ":h")
				require("telescope.builtin")[mode]({ cwd = basedir })
			end
			local function on_attach(bufnr)
				local api = require("nvim-tree.api")
				local function opts(desc) return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true } end
				api.config.mappings.default_on_attach(bufnr)
				vim.keymap.set("n", "l", api.node.open.edit, opts("Open"))
				vim.keymap.set("n", "o", api.node.open.edit, opts("Open"))
				vim.keymap.set("n", "<CR>", api.node.open.edit, opts("Open"))
				vim.keymap.set("n", "v", api.node.open.vertical, opts("Open: Vertical Split"))
				vim.keymap.set("n", "h", api.node.navigate.parent_close, opts("Close Directory"))
				vim.keymap.set("n", "C", api.tree.change_root_to_node, opts("CD"))
				vim.keymap.set("n", "gtg", function() start_telescope("live_grep") end, opts("Telescope Live Grep"))
				vim.keymap.set("n", "gtf", function() start_telescope("find_files") end, opts("Telescope Find File"))
			end
			local user = require("user.nvim-tree_config")
			require("nvim-tree").setup({
				on_attach = on_attach,
				auto_reload_on_write = false,
				sync_root_with_cwd = true,
				respect_buf_cwd = true,
				view = user.view,
				renderer = {
					highlight_git = "name",
					root_folder_label = ":t",
					icons = {
						padding = " ",
						glyphs = {
							default = icons.ui.Text,
							symlink = icons.ui.FileSymlink,
							bookmark = icons.ui.BookMark,
							modified = icons.ui.Circle,
							folder = {
								arrow_closed = icons.ui.TriangleShortArrowRight,
								arrow_open = icons.ui.TriangleShortArrowDown,
								default = icons.ui.Folder,
								open = icons.ui.FolderOpen,
								symlink_open = icons.ui.FolderOpen,
							},
							git = {
								unstaged = icons.git.FileUnstaged,
								staged = icons.git.FileStaged,
								unmerged = icons.git.FileUnmerged,
								renamed = icons.git.FileRenamed,
								untracked = icons.git.FileUntracked,
								deleted = icons.git.FileDeleted,
							},
						},
					},
				},
				update_focused_file = { enable = true, update_root = { enable = true } },
				diagnostics = { enable = true, debounce_delay = 50, icons = { hint = icons.diagnostics.BoldHint } },
				filters = vim.tbl_extend("force", { git_ignored = false, custom = { "node_modules", "\\.cache" } }, user.filters),
				filesystem_watchers = { ignore_dirs = {} },
				actions = {
					open_file = {
						resize_window = false,
						window_picker = {
							exclude = { filetype = { "notify", "lazy", "qf", "diff", "fugitive", "fugitiveblame" } },
						},
					},
				},
			})
		end,
	},

	{
		"akinsho/toggleterm.nvim",
		cmd = { "ToggleTerm", "TermExec", "ToggleTermToggleAll", "ToggleTermSendCurrentLine", "ToggleTermSendVisualLines", "ToggleTermSendVisualSelection" },
		keys = { [[<c-\>]] },
		init = function() require("core.terminal").init() end,
		opts = {
			size = 20,
			open_mapping = [[<c-\>]],
			hide_numbers = false,
			shading_factor = 2,
			persist_size = false,
			direction = "float",
			float_opts = { border = "curved" },
			highlights = { FloatBorder = { link = "Normal" }, NormalFloat = { link = "Normal" } },
		},
	},

	{
		"DrKJeff16/project.nvim",
		event = "VimEnter",
		cmd = "Telescope projects",
		config = function()
			require("project").setup({
				lsp = { enabled = false },
				patterns = { ".git", "_darcs", ".hg", ".bzr", ".svn", "Makefile", "package.json", "pom.xml" },
			})
		end,
	},

	{
		"lewis6991/gitsigns.nvim",
		event = "User FileOpened",
		cmd = "Gitsigns",
		opts = {
			signs = {
				add = { text = icons.ui.BoldLineLeft },
				change = { text = icons.ui.BoldLineLeft },
				delete = { text = icons.ui.Triangle },
				topdelete = { text = icons.ui.Triangle },
				changedelete = { text = icons.ui.BoldLineLeft },
			},
			attach_to_untracked = true,
			current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
			update_debounce = 200,
			preview_config = { border = "rounded" },
		},
	},

	{
		"numToStr/Comment.nvim",
		event = "User FileOpened",
		keys = {
			{ "gc", mode = { "n", "v" } },
			{ "gb", mode = { "n", "v" } },
			{ "<leader>/", "<Plug>(comment_toggle_linewise_current)", desc = "Comment toggle current line" },
			{ "<leader>/", "<Plug>(comment_toggle_linewise_visual)", mode = "v", desc = "Comment toggle linewise (visual)" },
		},
		dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
		config = function()
			require("ts_context_commentstring").setup({
				enable_autocmd = false,
				languages = { c = { __default = "// %s", __multiline = "/* %s */" } },
			})
			require("Comment").setup({
				ignore = "^$",
				pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
			})
		end,
	},
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		config = function()
			require("nvim-autopairs").setup({
				check_ts = true,
				enable_check_bracket_line = false,
				ts_config = { lua = { "string", "source" }, javascript = { "string", "template_string" }, java = false },
				disable_filetype = { "TelescopePrompt", "spectre_panel" },
				disable_in_macro = false,
				ignored_next_char = "[%w%%%'%[%\"%.]",
				fast_wrap = { pattern = "[%'%\"%)%>%]%)%}%,]" },
			})
		end,
	},

	{
		"LunarVim/bigfile.nvim",
		event = { "FileReadPre", "BufReadPre", "User FileOpened" },
		opts = {},
	},
}
