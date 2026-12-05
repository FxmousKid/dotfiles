local M = {}

M.personal_leader = "\\"
M.keymap_opts = { noremap = true, silent = true }

-- which-key v1 style tables ({ key = { rhs, "desc" }, name = "Group" }),
-- flattened into which-key v3 specs. Kept so the keymap files read as before.
local function flatten(mappings, prefix, opts, out)
	for key, val in pairs(mappings) do
		if key == "name" then
			table.insert(out, { prefix, group = val, mode = opts.mode, buffer = opts.buffer })
		elseif type(val) == "table" and val[1] == nil and val[2] == nil then
			flatten(val, prefix .. key, opts, out)
		elseif type(val) == "table" then
			local spec = { prefix .. key, mode = opts.mode, buffer = opts.buffer, silent = opts.silent, noremap = opts.noremap, nowait = opts.nowait }
			if val[2] then
				spec[2] = val[1]
				spec.desc = val[2]
			else
				spec.desc = val[1] -- { "desc" } only: label an existing keymap
			end
			table.insert(out, spec)
		end
	end
	return out
end

function M.which_key_register(mappings, opts)
	opts = opts or {}
	local specs = flatten(mappings, opts.prefix or "", { mode = opts.mode or "n", buffer = opts.buffer, silent = opts.silent, noremap = opts.noremap, nowait = opts.nowait }, {})
	local add = function() require("which-key").add(specs) end
	if package.loaded["which-key"] then
		add()
	else
		-- which-key loads on VeryLazy; queue until then.
		M.pending = M.pending or {}
		table.insert(M.pending, add)
	end
end

function M.flush_pending()
	for _, add in ipairs(M.pending or {}) do
		add()
	end
	M.pending = nil
end

function M.load_plugin(name)
	local ok, lazy = pcall(require, "lazy")
	if ok then
		pcall(lazy.load, { plugins = { name } })
	end
end

return M
