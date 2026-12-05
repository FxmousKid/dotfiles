-- Editing tools LunarVim ships: which-key, telescope, nvim-tree, lir,
-- toggleterm, project, gitsigns, comments, autopairs, bigfile.
local icons = require("core.icons")
local choices = require("core.choices")

return {
	{
		-- v3 with the "classic" layout: the bottom panel LunarVim's v1 showed.
		"folke/which-key.nvim",
		event = "VeryLazy",
		cmd = "WhichKey",
		config = function()
			local wk = require("which-key")
			wk.setup({
				preset = "classic",
				-- which-key v1 (LunarVim) opened the popup after 'timeoutlen'
				delay = function() return vim.o.timeoutlen end,
				plugins = {
					marks = false,
					registers = false,
					spelling = { enabled = true, suggestions = 20 },
					presets = { operators = false, motions = false, text_objects = false, windows = false, nav = false, z = false, g = false },
				},
				icons = {
					breadcrumb = icons.ui.DoubleChevronRight,
					separator = icons.ui.BoldArrowRight,
					group = icons.ui.Plus,
					mappings = false,
				},
				keys = { scroll_down = "<c-d>", scroll_up = "<c-u>" },
				win = {
					border = "single",
					padding = { 2, 2 },
					wo = { winblend = 0 },
				},
				layout = { width = { min = 20, max = 50 }, spacing = 3, align = "left" },
				show_help = true,
				show_keys = true,
				-- LunarVim's triggers_blacklist: no popup for j/k in insert and visual mode.
				triggers = { { "<auto>", mode = "nxso" } },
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
			local previewers = require("telescope.previewers")
			local sorters = require("telescope.sorters")
			local send_to_qf = function(...)
				actions.smart_send_to_qflist(...)
				actions.open_qflist(...)
			end
			local defaults = require("telescope.themes").get_dropdown({
				prompt_prefix = icons.ui.Telescope .. " ",
				selection_caret = icons.ui.Forward .. " ",
				entry_prefix = "  ",
				initial_mode = "insert",
				selection_strategy = "reset",
				layout_config = {},
				vimgrep_arguments = { "rg", "--color=never", "--no-heading", "--with-filename", "--line-number", "--column", "--smart-case", "--hidden", "--glob=!.git/" },
				mappings = {
					i = {
						["<C-n>"] = actions.move_selection_next,
						["<C-p>"] = actions.move_selection_previous,
						["<C-c>"] = actions.close,
						["<C-j>"] = actions.cycle_history_next,
						["<C-k>"] = actions.cycle_history_prev,
						["<C-q>"] = send_to_qf,
						["<CR>"] = actions.select_default,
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
				color_devicons = true,
				set_env = { COLORTERM = "truecolor" },
			})
			local telescope = require("telescope")
			telescope.setup({
				file_previewer = previewers.vim_buffer_cat.new,
				grep_previewer = previewers.vim_buffer_vimgrep.new,
				qflist_previewer = previewers.vim_buffer_qflist.new,
				file_sorter = sorters.get_fuzzy_file,
				generic_sorter = sorters.get_generic_fuzzy_sorter,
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
				extensions = {
					fzf = { fuzzy = true, override_generic_sorter = true, override_file_sorter = true, case_mode = "smart_case" },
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
				disable_netrw = false,
				hijack_cursor = false,
				hijack_netrw = true,
				hijack_unnamed_buffer_when_opening = false,
				sort = { sorter = "name", folders_first = true, files_first = false },
				prefer_startup_root = false,
				sync_root_with_cwd = true,
				reload_on_bufenter = false,
				respect_buf_cwd = true, -- project.nvim is active
				select_prompts = false,
				view = vim.tbl_extend("force", user.view, { side = "left" }),
				renderer = {
					add_trailing = false,
					group_empty = false,
					highlight_git = "name",
					highlight_opened_files = "none",
					root_folder_label = ":t",
					full_name = false,
					indent_width = 2,
					special_files = { "Cargo.toml", "Makefile", "README.md", "readme.md" },
					symlink_destination = true,
					highlight_diagnostics = "none",
					highlight_modified = "none",
					highlight_bookmarks = "none",
					highlight_clipboard = "name",
					indent_markers = { enable = false, inline_arrows = true },
					icons = {
						web_devicons = { file = { enable = true, color = true }, folder = { enable = false, color = true } },
						git_placement = "before",
						padding = " ",
						symlink_arrow = " ➛ ",
						modified_placement = "after",
						diagnostics_placement = "signcolumn",
						bookmarks_placement = "signcolumn",
						show = { file = true, folder = true, folder_arrow = true, git = true, modified = true, diagnostics = true, bookmarks = true },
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
								empty = icons.ui.EmptyFolder,
								empty_open = icons.ui.EmptyFolderOpen,
								symlink = icons.ui.FolderSymlink,
								symlink_open = icons.ui.FolderOpen,
							},
							git = {
								unstaged = icons.git.FileUnstaged,
								staged = icons.git.FileStaged,
								unmerged = icons.git.FileUnmerged,
								renamed = icons.git.FileRenamed,
								untracked = icons.git.FileUntracked,
								deleted = icons.git.FileDeleted,
								ignored = icons.git.FileIgnored,
							},
						},
					},
				},
				hijack_directories = { enable = false, auto_open = true },
				update_focused_file = { enable = true, update_root = { enable = true, ignore_list = {} }, exclude = false },
				diagnostics = {
					enable = true,
					show_on_dirs = false,
					show_on_open_dirs = true,
					debounce_delay = 50,
					severity = { min = vim.diagnostic.severity.HINT, max = vim.diagnostic.severity.ERROR },
					icons = {
						hint = icons.diagnostics.BoldHint,
						info = icons.diagnostics.BoldInformation,
						warning = icons.diagnostics.BoldWarning,
						error = icons.diagnostics.BoldError,
					},
				},
				filters = vim.tbl_extend("force", {
					enable = true,
					git_clean = false,
					git_ignored = false,
					no_bookmark = false,
					no_buffer = false,
					custom = { "node_modules", "\\.cache" },
					exclude = {},
				}, user.filters),
				filesystem_watchers = { enable = true, debounce_delay = 50, ignore_dirs = {} },
				git = { enable = true, show_on_dirs = true, show_on_open_dirs = true, disable_for_dirs = {}, timeout = 400 },
				actions = {
					use_system_clipboard = true,
					change_dir = { enable = true, global = false, restrict_above_cwd = false },
					expand_all = { max_folder_discovery = 300, exclude = {} },
					file_popup = { open_win_config = { col = 1, row = 1, relative = "cursor", border = "shadow", style = "minimal" } },
					open_file = {
						quit_on_open = false,
						eject = true,
						resize_window = false,
						window_picker = {
							enable = true,
							picker = "default",
							chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890",
							exclude = {
								filetype = { "notify", "lazy", "qf", "diff", "fugitive", "fugitiveblame" },
								buftype = { "nofile", "terminal", "help" },
							},
						},
					},
					remove_file = { close_window = true },
				},
				live_filter = { prefix = "[FILTER]: ", always_show_folders = true },
				tab = { sync = { open = false, close = false, ignore = {} } },
				notify = { threshold = vim.log.levels.INFO, absolute_path = true },
				ui = { confirm = { remove = true, trash = true, default_yes = false } },
				modified = { enable = false, show_on_dirs = true, show_on_open_dirs = true },
				help = { sort_by = "key" },
			})
		end,
	},

	{
		-- Opens when you start Neovim on a directory (`nvim .`), like LunarVim.
		"tamago324/lir.nvim",
		event = "User DirOpened",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			local actions = require("lir.actions")
			local clipboard = require("lir.clipboard.actions")
			require("lir").setup({
				show_hidden_files = false,
				ignore = {},
				devicons = { enable = true, highlight_dirname = true },
				mappings = {
					["l"] = actions.edit,
					["<CR>"] = actions.edit,
					["<C-s>"] = actions.split,
					["v"] = actions.vsplit,
					["<C-t>"] = actions.tabedit,
					["h"] = actions.up,
					["q"] = actions.quit,
					["A"] = actions.mkdir,
					["a"] = actions.newfile,
					["r"] = actions.rename,
					["@"] = actions.cd,
					["Y"] = actions.yank_path,
					["i"] = actions.toggle_show_hidden,
					["d"] = actions.delete,
					["J"] = function()
						require("lir.mark.actions").toggle_mark()
						vim.cmd("normal! j")
					end,
					["c"] = clipboard.copy,
					["x"] = clipboard.cut,
					["p"] = clipboard.paste,
				},
				float = {
					winblend = 0,
					curdir_window = { enable = false, highlight_dirname = true },
					win_opts = function()
						return { border = "rounded", width = math.floor(vim.o.columns * 0.7), height = math.floor(vim.o.lines * 0.7) }
					end,
				},
				hide_cursor = false,
				on_init = function()
					vim.api.nvim_buf_set_keymap(0, "x", "J", ':<C-u>lua require"lir.mark.actions".toggle_mark("v")<CR>', { noremap = true, silent = true })
				end,
			})
			local ok, devicons = pcall(require, "nvim-web-devicons")
			if ok then
				local hl = vim.api.nvim_get_hl(0, { name = "NvimTreeFolderIcon", link = false }).fg
				devicons.set_icon({
					lir_folder_icon = { icon = "", color = hl and string.format("#%06x", hl) or "#42A5F5", name = "LirFolderNode" },
				})
			end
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
			hide_numbers = false, -- yours (LunarVim's default was true)
			shade_filetypes = {},
			shade_terminals = true,
			shading_factor = 2,
			start_in_insert = true,
			insert_mappings = true,
			persist_size = false,
			direction = "float",
			close_on_exit = true,
			auto_scroll = true,
			float_opts = { border = "curved", winblend = 0 },
			highlights = { FloatBorder = { link = "Normal" }, NormalFloat = { link = "Normal" } },
			winbar = { enabled = false },
		},
	},

	{
		-- Maintained fork of ahmedkhalf/project.nvim (archived), same module.
		"DrKJeff16/project.nvim",
		event = "VimEnter",
		cmd = "Telescope projects",
		config = function()
			require("project").setup({
				manual_mode = false,
				lsp = { enabled = false }, -- LunarVim's detection_methods = { "pattern" }
				patterns = { ".git", "_darcs", ".hg", ".bzr", ".svn", "Makefile", "package.json", "pom.xml" },
				exclude_dirs = {},
				show_hidden = false,
				silent_chdir = true,
				scope_chdir = "global",
				datapath = vim.fn.stdpath("cache"),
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
			signcolumn = true,
			numhl = false,
			linehl = false,
			word_diff = false,
			watch_gitdir = { interval = 1000, follow_files = true },
			attach_to_untracked = true,
			current_line_blame = false,
			current_line_blame_opts = { virt_text = true, virt_text_pos = "eol", delay = 1000, ignore_whitespace = false },
			current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
			sign_priority = 6,
			update_debounce = 200,
			max_file_length = 40000,
			preview_config = { border = "rounded", style = "minimal", relative = "cursor", row = 0, col = 1 },
		},
	},

	-- Comments: see core/choices.lua ------------------------------------
	{
		"numToStr/Comment.nvim",
		cond = choices.comment == "comment",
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
					-- LunarVim commented C lines with //; the current plugin maps C to /* */
					languages = { c = { __default = "// %s", __multiline = "/* %s */" } },
				})
			require("Comment").setup({
				padding = true,
				sticky = true,
				ignore = "^$",
				mappings = { basic = true, extra = true },
				toggler = { line = "gcc", block = "gbc" },
				opleader = { line = "gc", block = "gb" },
				extra = { above = "gcO", below = "gco", eol = "gcA" },
				pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
			})
		end,
	},
	{
		-- Neovim's built-in gc/gcc, with the comment style of embedded
		-- languages (JSX, Vue, markdown code blocks) from ts-comments.
		"folke/ts-comments.nvim",
		cond = choices.comment == "native",
		event = "User FileOpened",
		opts = {},
		init = function()
			if choices.comment == "native" then
				vim.keymap.set("n", "<leader>/", "gcc", { remap = true, desc = "Comment toggle current line" })
				vim.keymap.set("v", "<leader>/", "gc", { remap = true, desc = "Comment toggle linewise (visual)" })
			end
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
				ignored_next_char = string.gsub([[ [%w%%%'%[%"%.] ]], "%s+", ""),
				enable_moveright = true,
				enable_afterquote = true,
				map_c_w = false,
				map_bs = true,
				disable_in_visualblock = false,
				fast_wrap = {
					map = "<M-e>",
					chars = { "{", "[", "(", '"', "'" },
					pattern = string.gsub([[ [%'%"%)%>%]%)%}%,] ]], "%s+", ""),
					offset = 0,
					end_key = "$",
					keys = "qwertyuiopzxcvbnmasdfghjkl",
					check_comma = true,
					highlight = "Search",
					highlight_grey = "Comment",
				},
			})
			-- nvim-cmp only: add "(" after confirming a function (blink does it itself).
			local ok, cmp = pcall(require, "cmp")
			if ok then
				cmp.event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
			end
		end,
	},

	{
		"LunarVim/bigfile.nvim",
		event = { "FileReadPre", "BufReadPre", "User FileOpened" },
		opts = {},
	},
}
