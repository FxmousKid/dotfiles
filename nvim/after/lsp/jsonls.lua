-- JSON schemas from SchemaStore (LunarVim's jsonls provider).
return {
	before_init = function(_, config)
		config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
			json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } },
		})
	end,
}
