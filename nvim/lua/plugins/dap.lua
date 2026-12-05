-- Debugging: nvim-dap + nvim-dap-ui with LunarVim's signs and layout, and
-- your codelldb setup for C/C++ (was ftplugin/c.lua).
local icons = require("core.icons")

return {
	{
		"mfussenegger/nvim-dap",
		lazy = true,
		dependencies = { "rcarriga/nvim-dap-ui" },
		config = function()
			local dap = require("dap")
			vim.fn.sign_define("DapBreakpoint", { text = icons.ui.Bug, texthl = "DiagnosticSignError", linehl = "", numhl = "" })
			vim.fn.sign_define("DapBreakpointRejected", { text = icons.ui.Bug, texthl = "DiagnosticSignError", linehl = "", numhl = "" })
			vim.fn.sign_define("DapStopped", { text = icons.ui.BoldArrowRight, texthl = "DiagnosticSignWarn", linehl = "Visual", numhl = "DiagnosticSignWarn" })
			dap.set_log_level("info")

			-- install codelldb with :MasonInstall codelldb
			dap.adapters.codelldb = {
				type = "server",
				port = "${port}",
				executable = { command = "codelldb", args = { "--port", "${port}" } },
			}
			dap.configurations.cpp = {
				{
					name = "Launch file",
					type = "codelldb",
					request = "launch",
					program = function()
						local path
						vim.ui.input({ prompt = "Path to executable: ", default = vim.uv.cwd() .. "/build/" }, function(input) path = input end)
						vim.cmd("redraw")
						return path
					end,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
				},
			}
			dap.configurations.c = dap.configurations.cpp
		end,
	},

	{
		"rcarriga/nvim-dap-ui",
		lazy = true,
		dependencies = { "nvim-neotest/nvim-nio" },
		config = function()
			local dap, dapui = require("dap"), require("dapui")
			dapui.setup({
				icons = { expanded = "", collapsed = "", circular = "" },
				mappings = { expand = { "<CR>", "<2-LeftMouse>" }, open = "o", remove = "d", edit = "e", repl = "r", toggle = "t" },
				element_mappings = {},
				expand_lines = true,
				layouts = {
					{
						elements = { { id = "scopes", size = 0.33 }, { id = "breakpoints", size = 0.17 }, { id = "stacks", size = 0.25 }, { id = "watches", size = 0.25 } },
						size = 0.33,
						position = "right",
					},
					{ elements = { { id = "repl", size = 0.45 }, { id = "console", size = 0.55 } }, size = 0.27, position = "bottom" },
				},
				controls = {
					enabled = true,
					element = "repl",
					icons = { pause = "", play = "", step_into = "", step_over = "", step_out = "", step_back = "", run_last = "", terminate = "", },
				},
				floating = { max_height = 0.9, max_width = 0.5, border = "rounded", mappings = { close = { "q", "<Esc>" } } },
				windows = { indent = 1 },
				render = { max_type_length = nil, max_value_lines = 100 },
			})
			dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
		end,
	},
}
