-- YAML schemas from SchemaStore (LunarVim's yamlls provider).
return {
	before_init = function(_, config)
		config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
			yaml = {
				hover = true,
				completion = true,
				validate = true,
				schemaStore = { enable = false, url = "" },
				schemas = require("schemastore").yaml.schemas(),
			},
		})
	end,
}
