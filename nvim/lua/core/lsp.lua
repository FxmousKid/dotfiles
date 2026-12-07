-- Server settings live in after/lsp/<server>.lua (after/ so they override nvim-lspconfig's lsp/).
local M = {}

-- Enabled by M.enable(); mason-lspconfig's automatic_enable skips these and never_auto.
M.manual = { "clangd", "pyright", "lua_ls", "bashls", "kotlin_language_server" }
M.never_auto = { "jdtls", "ruff" } -- jdtls is started by nvim-jdtls (ftplugin/java.lua)

function M.capabilities()
	local caps = vim.lsp.protocol.make_client_capabilities()
	local ok_blink, blink = pcall(require, "blink.cmp")
	if ok_blink then
		return blink.get_lsp_capabilities(caps)
	end
	return caps
end

local function buffer_keymaps(bufnr)
	local map = function(lhs, rhs, desc)
		vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
	end
	map("K", function() vim.lsp.buf.hover({ border = "rounded" }) end, "Show hover")
	map("gd", vim.lsp.buf.definition, "Goto definition")
	map("gD", vim.lsp.buf.declaration, "Goto Declaration")
	map("gr", vim.lsp.buf.references, "Goto references")
	map("gI", vim.lsp.buf.implementation, "Goto Implementation")
	map("gs", function() vim.lsp.buf.signature_help({ border = "rounded" }) end, "show signature help")
	map("gl", function()
		local float = vim.diagnostic.config().float
		if float then
			local config = type(float) == "table" and vim.deepcopy(float) or {}
			config.scope = "line"
			vim.diagnostic.open_float(config)
		end
	end, "Show line diagnostics")
end

local function on_attach(client, bufnr)
	buffer_keymaps(bufnr)

	if client:supports_method("textDocument/codeLens") then
		vim.lsp.codelens.enable(true, { bufnr = bufnr })
	end

	if client:supports_method("textDocument/documentSymbol") then
		local ok, navic = pcall(require, "nvim-navic")
		if ok then
			navic.attach(client, bufnr)
		end
	end
end

function M.setup()
	-- The global gr* defaults would make the buffer-local "gr" wait for 'timeoutlen'.
	for _, lhs in ipairs({ "grn", "gra", "grr", "gri", "grt", "grx" }) do
		pcall(vim.keymap.del, "n", lhs)
		pcall(vim.keymap.del, "x", lhs)
	end

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("core_lsp_attach", { clear = true }),
		callback = function(args)
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if client then
				on_attach(client, args.buf)
			end
		end,
	})
end

function M.enable()
	vim.lsp.config("*", { capabilities = M.capabilities() })
	vim.lsp.enable(M.manual)
end

return M
