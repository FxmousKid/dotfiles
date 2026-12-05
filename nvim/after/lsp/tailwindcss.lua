-- Start only inside a Tailwind project, as LunarVim's lspconfig did.
-- Current nvim-lspconfig also treats any git repository as a Tailwind v4
-- project, which started a tailwind server on every markdown/html file.
local markers = {
	"tailwind.config.js", "tailwind.config.cjs", "tailwind.config.mjs", "tailwind.config.ts",
	"postcss.config.js", "postcss.config.cjs", "postcss.config.mjs", "postcss.config.ts",
}

return {
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		local found = vim.fs.find(markers, { path = fname, upward = true })[1]
		if not found then
			-- Tailwind v4: no config file, but tailwindcss in package.json
			for _, pkg in ipairs(vim.fs.find("package.json", { path = fname, upward = true, limit = math.huge })) do
				local ok, text = pcall(vim.fn.readfile, pkg)
				if ok and table.concat(text, "\n"):find('"tailwindcss"', 1, true) then
					found = pkg
					break
				end
			end
		end
		if found then
			on_dir(vim.fs.dirname(found))
		end
	end,
}
