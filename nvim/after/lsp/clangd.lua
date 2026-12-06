local flags = {
	"--background-index",
	"--fallback-style=Google",
	"--all-scopes-completion",
	"--clang-tidy",
	"--log=error",
	"--completion-style=detailed",
	"--pch-storage=memory",
	"--enable-config",
	"--offset-encoding=utf-16",
	"--header-insertion=never",
}
-- Optional machine-specific flags.
local ok, project_config = pcall(require, "rhel.clangd_wrl")
if ok then
	flags = vim.tbl_deep_extend("keep", project_config, flags)
end
return { cmd = { "clangd", unpack(flags) } }
