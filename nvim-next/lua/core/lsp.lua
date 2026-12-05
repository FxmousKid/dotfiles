-- LSP on Neovim's built-in client (0.11+), replacing LunarVim's lsp manager.
--
-- * Server settings live in after/lsp/<server>.lua (Neovim reads them natively; after/ so
-- they override the defaults nvim-lspconfig ships in its own lsp/).
-- * Servers installed with Mason start automatically (mason-lspconfig's
--   automatic_enable, see lua/plugins/lsp.lua), like LunarVim did.
-- * What LunarVim's common_on_attach did is done here, once, on LspAttach:
--   buffer keymaps, omnifunc/formatexpr, code lenses, breadcrumbs.
local M = {}

-- Servers you configure yourself (after/lsp/*.lua). Mason's automatic enabling
-- skips them, plus the ones LunarVim never auto-started.
M.manual = { "clangd", "pyright", "lua_ls", "bashls", "kotlin_language_server" }
M.never_auto = {
	-- yours
	"ruff", "ruff_lsp", "jdtls", -- jdtls is started by nvim-jdtls (ftplugin/java.lua)
	-- LunarVim's skipped_servers (lsp/config.lua)
	"angularls", "ansiblels", "antlersls", "ast_grep", "azure_pipelines_ls", "basedpyright", "biome", "ccls",
	"cssmodules_ls", "custom_elements_ls", "denols", "docker_compose_language_service", "dprint", "elp", "ember",
	"emmet_language_server", "emmet_ls", "eslint", "eslintls", "fennel_language_server", "gitlab_ci_ls", "glint",
	"glslls", "golangci_lint_ls", "gradle_ls", "graphql", "hdl_checker", "hydra_lsp", "htmx",
	"java_language_server", "jedi_language_server", "lexical", "ltex", "lwc_ls", "mdx_analyzer", "neocmake",
	"nim_langserver", "ocamlls", "omnisharp", "phpactor", "psalm", "pylsp", "pylyzer", "pyre", "quick_lint_js",
	"reason_ls", "rnix", "rome", "rubocop", "ruby_ls", "ruby_lsp", "scry", "snyk_ls", "solang", "solc",
	"solidity_ls", "solidity_ls_nomicfoundation", "sorbet", "sourcekit", "somesass_ls", "sourcery", "spectral",
	"sqlls", "sqls", "standardrb", "stimulus_ls", "stylelint_lsp", "svlangserver", "swift_mesonls", "templ",
	"tflint", "unocss", "vacuum", "verible", "v_analyzer", "vtsls", "vuels",
}

function M.capabilities()
	local caps = vim.lsp.protocol.make_client_capabilities()
	local ok_blink, blink = pcall(require, "blink.cmp")
	if ok_blink then
		return blink.get_lsp_capabilities(caps)
	end
	local ok_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
	if ok_cmp then
		return cmp_lsp.default_capabilities()
	end
	return caps
end

-- LunarVim's format: LSP formatting (it had no none-ls sources configured).
function M.format(opts)
	return vim.lsp.buf.format(opts or {})
end

local function buffer_keymaps(bufnr)
	local map = function(lhs, rhs, desc)
		vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc, noremap = true, silent = true })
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
	vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"
	vim.bo[bufnr].formatexpr = "v:lua.vim.lsp.formatexpr(#{timeout_ms:500})"

	if client:supports_method("textDocument/codeLens") then
		-- 0.12 keeps code lenses up to date itself (LunarVim refreshed them on
		-- BufEnter/InsertLeave with the now-deprecated codelens.refresh).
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
	-- Neovim 0.11+ maps grn/gra/grr/gri/grt/gO globally. LunarVim's buffer "gr"
	-- (references) would then wait 'timeoutlen' for a second key; remove them.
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

-- Called from the nvim-lspconfig spec when the first file opens (LunarVim's
-- "User FileOpened"), after the completion plugin is loaded, so servers get
-- its capabilities. vim.lsp.enable also attaches to buffers already open.
function M.enable()
	vim.lsp.config("*", { capabilities = M.capabilities() })
	vim.lsp.enable(M.manual)
end

return M
