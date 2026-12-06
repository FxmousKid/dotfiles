require("neogen").setup({
	languages = {
		lua = { template = { annotation_convention = "ldoc" } },
		typescript = { template = { annotation_convention = "jsdoc" } },
	},
})
