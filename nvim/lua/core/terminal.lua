-- toggleterm helpers from LunarVim: <M-1/2/3> terminals and <Space>gg lazygit.
local M = {}

M.execs = {
	{ nil, "<M-1>", "Horizontal Terminal", "horizontal", 0.3 },
	{ nil, "<M-2>", "Vertical Terminal", "vertical", 0.4 },
	{ nil, "<M-3>", "Float Terminal", "float", nil },
}

local function dynamic_size(direction, size)
	size = size or 20
	if direction ~= "float" and tostring(size):find(".", 1, true) then
		size = math.min(size, 1.0)
		local win = vim.api.nvim_get_current_win()
		local w, h = vim.api.nvim_win_get_width(win), vim.api.nvim_win_get_height(win)
		return (direction == "horizontal" and h or w) * size
	end
	return size
end

-- Runs from toggleterm's init, so the keys exist before the plugin loads.
function M.init()
	for i, exec in ipairs(M.execs) do
		local direction = exec[4]
		vim.keymap.set({ "n", "t" }, exec[2], function()
			local Terminal = require("toggleterm.terminal").Terminal
			local term = Terminal:new({ cmd = exec[1] or vim.o.shell, count = i + 100, direction = direction })
			term:toggle(dynamic_size(direction, exec[5]), direction)
		end, { desc = exec[3], noremap = true, silent = true })
	end
end

function M.lazygit_toggle()
	local Terminal = require("toggleterm.terminal").Terminal
	Terminal:new({
		cmd = "lazygit",
		hidden = true,
		direction = "float",
		float_opts = { border = "none", width = 100000, height = 100000, zindex = 200 },
		on_open = function() vim.cmd("startinsert!") end,
		count = 99,
	}):toggle()
end

return M
