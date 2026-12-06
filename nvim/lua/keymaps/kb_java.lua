local common = require("keymaps.common")

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("UserJavaKeymaps", { clear = true }),
	pattern = "java",
	callback = function(args)
		local map = function(mode, lhs, rhs, desc)
			vim.keymap.set(mode, "\\C" .. lhs, rhs, { silent = true, nowait = true, buffer = args.buf, desc = desc })
		end
		map("n", "o", "<cmd>lua require'jdtls'.organize_imports()<cr>", "Organize Imports")
		map("n", "v", "<cmd>lua require('jdtls').extract_variable()<cr>", "Extract Variable")
		map("n", "c", "<cmd>lua require('jdtls').extract_constant()<cr>", "Extract Constant")
		map("n", "t", "<cmd>lua require'jdtls'.test_nearest_method()<cr>", "Test Method")
		map("n", "T", "<cmd>lua require'jdtls'.test_class()<cr>", "Test Class")
		map("n", "u", "<cmd>JdtUpdateConfig<cr>", "Update Config")
		map("v", "v", "<esc><cmd>lua require('jdtls').extract_variable(true)<cr>", "Extract Variable")
		map("v", "c", "<esc><cmd>lua require('jdtls').extract_constant(true)<cr>", "Extract Constant")
		map("v", "m", "<esc><cmd>lua require('jdtls').extract_method(true)<cr>", "Extract Method")
		common.which_key_add({ { "\\C", group = "Java", mode = { "n", "v" }, buffer = args.buf } })
	end,
})
