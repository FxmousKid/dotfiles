-- toggleterm: <M-1/2/3> terminals and the lazygit float.
local M = {}

-- key, description, direction, share of the current window
local terminals = {
	{ "<M-1>", "Horizontal Terminal", "horizontal", 0.3 },
	{ "<M-2>", "Vertical Terminal", "vertical", 0.4 },
	{ "<M-3>", "Float Terminal", "float" },
}

-- Runs from toggleterm's init, so the keys exist before the plugin loads.
function M.init()
	for i, t in ipairs(terminals) do
		local key, desc, direction, ratio = unpack(t)
		vim.keymap.set({ "n", "t" }, key, function()
			local term = require("toggleterm.terminal").Terminal:new({ cmd = vim.o.shell, count = i + 100, direction = direction })
			local size
			if ratio then
				local win = vim.api.nvim_get_current_win()
				size = (direction == "horizontal" and vim.api.nvim_win_get_height(win) or vim.api.nvim_win_get_width(win)) * ratio
			end
			term:toggle(size, direction)
		end, { desc = desc, silent = true })
	end
end

function M.lazygit_toggle()
	require("toggleterm.terminal").Terminal:new({
		cmd = "lazygit",
		hidden = true,
		direction = "float",
		float_opts = { border = "none", width = 100000, height = 100000, zindex = 200 },
		on_open = function() vim.cmd("startinsert!") end,
		count = 99,
	}):toggle()
end

return M
