return {
	{ "github/copilot.vim", event = "InsertEnter" },
	{
		"fxmouskid/codesnap.nvim",
		-- GCC 15 rejects the bundled Oniguruma's C signatures.
		build = vim.fn.executable("cargo") == 1 and vim.fn.executable("clang") == 1 and "CC=clang make build_generator" or nil,
		cmd = { "CodeSnap", "CodeSnapSave", "CodeSnapASCII", "CodeSnapHighlight", "CodeSnapHighlightSave" },
		config = function() require("user.codesnap") end,
	},
	{ "p00f/clangd_extensions.nvim", ft = { "c", "cpp", "objc", "objcpp", "cuda" } },
	{ "mg979/vim-visual-multi" },
	{
		"windwp/nvim-ts-autotag",
		ft = { "html", "xml", "javascript", "javascriptreact", "typescript", "typescriptreact",
			"vue", "svelte", "astro", "php", "markdown" },
		config = function() require("user.nvim-ts-autotag") end,
	},
	{
		"danymat/neogen",
		cmd = "Neogen",
		config = function() require("user.neogen") end,
	},

	{
		"nosduco/remote-sshfs.nvim",
		cmd = { "RemoteSSHFSConnect", "RemoteSSHFSDisconnect", "RemoteSSHFSEdit",
			"RemoteSSHFSFindFiles", "RemoteSSHFSLiveGrep", "RemoteSSHFSReload" },
		dependencies = {
			"nvim-telescope/telescope.nvim",
			"nvim-lua/plenary.nvim"
		},
		config = function() require("user.remote-sshfs") end,
	},

	{
		"FabijanZulj/blame.nvim",
		cmd = "BlameToggle",
		opts = {},
	},

	{
		"let-def/texpresso.vim",
		ft = "tex",
	},

	{
		"lervag/vimtex",
		lazy = false,
		init = function()
			vim.g.tex_flavor = "latex"
			vim.g.vimtex_quickfix_mode = 0
			vim.g.vimtex_view_general_viewer = "open"
			vim.g.vimtex_view_general_options = "-a Preview @pdf"
			vim.g.vimtex_compiler_latexmk_engines = { ["_"] = "-lualatex" }
		end,
	},

	{
		"meznaric/key-analyzer.nvim",
		cmd = "KeyAnalyzer",
		opts = {}
	},

	{
		"folke/todo-comments.nvim",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {},
	},

	{
		"Diogo-ss/42-header.nvim",
		lazy = false,
		config = function() require("42header").setup({ default_map = false }) end,
	},

	{
		"folke/noice.nvim",
		event = "VeryLazy",
		opts = {
			-- Neovim 0.12 gives these messages kinds noice has no route for, so they would not show.
			routes = {
				{
					view = "notify",
					filter = {
						event = "msg_show",
						kind = { "undo", "quickfix", "shell_cmd", "shell_out", "shell_err", "shell_ret", "verbose" },
					},
					opts = { replace = true, merge = true, title = "Messages" },
				},
			},
		},
		dependencies = {
			"MunifTanjim/nui.nvim",
		},
	},

	{
		"OXY2DEV/markview.nvim",
		lazy = false,
		opts = {
			experimental = {
				check_rtp_message = false
			}
		}
	},

	{
		"leath-dub/snipe.nvim",
		branch = "snipe2",
		keys = {
			{";;", function () require("snipe").open_buffer_menu() end, desc = "Open Snipe buffer menu"}
		},
		opts = {
			hints = {
				-- no j/k: they move the cursor in the menu
				dictionary = "asdfghl;wertyuiop",
			},
			navigate = {
				cancel_snipe = "q",
			},
		},
	},
}
