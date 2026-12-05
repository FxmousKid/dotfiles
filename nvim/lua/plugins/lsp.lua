-- LSP: Neovim's built-in client (lua/core/lsp.lua, lsp/*.lua), server
-- definitions from nvim-lspconfig, installs from Mason, Lua types from lazydev.
local lsp = require("core.lsp")

return {
	{
		"mason-org/mason.nvim",
		cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUninstallAll", "MasonLog", "MasonUpdate" },
		-- Mason's bin/ goes on PATH at startup (cheap), like LunarVim's bootstrap,
		-- so servers resolve before Mason itself loads.
		init = function()
			local bin = vim.fn.stdpath("data") .. "/mason/bin"
			if not vim.env.PATH:find(bin, 1, true) then
				vim.env.PATH = bin .. ":" .. vim.env.PATH
			end
		end,
		opts = {
			PATH = "skip",
			ui = {
				check_outdated_packages_on_open = true,
				width = 0.8,
				height = 0.9,
				border = "rounded",
				icons = { package_installed = "◍", package_pending = "◍", package_uninstalled = "◍" },
			},
			max_concurrent_installers = 4,
		},
	},

	{
		"neovim/nvim-lspconfig",
		event = "User FileOpened",
		dependencies = {
			"mason-org/mason.nvim",
			"mason-org/mason-lspconfig.nvim",
			"b0o/schemastore.nvim",
		},
		config = function()
			-- Installed Mason servers start on their filetypes, as LunarVim's
			-- generated templates did; yours and LunarVim's skipped ones excluded.
			require("mason-lspconfig").setup({
				automatic_enable = { exclude = vim.list_extend(vim.deepcopy(lsp.manual), lsp.never_auto) },
			})
			lsp.enable()
		end,
	},

	{
		-- Replaces neodev (end of life): vim.* and plugin types in Lua files,
		-- loaded only for the libraries a file actually requires.
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},

	{ "b0o/schemastore.nvim", lazy = true },
	{ "mfussenegger/nvim-jdtls", ft = "java" },
}
