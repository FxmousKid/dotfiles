local lsp = require("core.lsp")

return {
	{
		"mason-org/mason.nvim",
		cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUninstallAll", "MasonLog", "MasonUpdate" },
		-- Servers must resolve before Mason loads.
		init = function()
			local bin = vim.fn.stdpath("data") .. "/mason/bin"
			if not vim.env.PATH:find(bin, 1, true) then
				vim.env.PATH = bin .. ":" .. vim.env.PATH
			end
		end,
		opts = {
			PATH = "skip",
			ui = { border = "rounded" },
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
			require("mason-lspconfig").setup({
				automatic_enable = { exclude = vim.list_extend(vim.deepcopy(lsp.manual), lsp.never_auto) },
			})
			lsp.enable()
		end,
	},

	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},

	{ "mfussenegger/nvim-jdtls", ft = "java" },
}
