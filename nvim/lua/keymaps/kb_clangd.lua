local common = require("keymaps.common")

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserClangdKeymaps", { clear = true }),
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if not (client and client.name == "clangd") then
			return
		end
		local map = function(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { silent = true, buffer = args.buf, desc = desc })
		end
		map("n", "\\lh", "<cmd>ClangdSwitchSourceHeader<cr>", "Switch source/header")
		map("x", "\\lA", "<cmd>ClangdAST<cr>", "Show Clangd AST")
		map("n", "\\lH", "<cmd>ClangdTypeHierarchy<cr>", "Show type hierarchy")
		map("n", "\\lt", "<cmd>ClangdSymbolInfo<cr>", "Show symbol info")
		map("n", "\\lm", "<cmd>ClangdMemoryUsage<cr>", "Show Clangd memory usage")
		common.which_key_add({ { "\\l", group = "Docs / LSP", mode = { "n", "x" }, buffer = args.buf } })
	end,
})
