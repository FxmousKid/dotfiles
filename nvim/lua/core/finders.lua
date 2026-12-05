-- <Space>f: git files when in a repo, otherwise all files (LunarVim's finder).
local M = {}

function M.find_project_files(opts)
	local builtin = require("telescope.builtin")
	opts = opts or {}
	if not pcall(builtin.git_files, opts) then
		builtin.find_files(opts)
	end
end

return M
