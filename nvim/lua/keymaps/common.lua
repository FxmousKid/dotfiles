local M = {}

-- which-key specs (group names), queued until which-key loads.
local pending = {}

function M.which_key_add(specs)
	if package.loaded["which-key"] then
		require("which-key").add(specs)
	else
		table.insert(pending, specs)
	end
end

function M.flush_pending()
	for _, specs in ipairs(pending) do
		require("which-key").add(specs)
	end
	pending = {}
end

return M
