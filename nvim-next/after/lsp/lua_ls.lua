-- lua_ls: lazydev.nvim adds Neovim's runtime and plugin types on demand.
return {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			workspace = { checkThirdParty = false },
		},
	},
}
