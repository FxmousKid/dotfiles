-- pyright without "unused" diagnostics (was lua/user/python_lsp.lua).
local function filter_unused(diagnostics)
	local kept = {}
	for _, d in ipairs(diagnostics) do
		local m = d.message or ""
		if not (m:match("is not accessed") or m:match("is assigned to but never used") or m:match("imported but unused")) then
			table.insert(kept, d)
		end
	end
	return kept
end

return {
	settings = {
		python = {
			analysis = {
				diagnosticSeverityOverrides = {
					reportUnusedClass = "none",
					reportUnusedFunction = "none",
					reportUnusedImport = "none",
					reportUnusedParameter = "none",
					reportUnusedVariable = "none",
				},
			},
		},
	},
	handlers = {
		["textDocument/publishDiagnostics"] = function(err, result, ctx)
			if result and result.diagnostics then
				result.diagnostics = filter_unused(result.diagnostics)
			end
			return vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx)
		end,
	},
}
