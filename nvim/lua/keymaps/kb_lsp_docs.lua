local common = require("keymaps.common")
local leader = common.personal_leader

vim.keymap.set({ "n", "i" }, leader .. "ls", "<cmd>LspStop<cr>",
	vim.tbl_extend("force", common.keymap_opts, { desc = "Stop LSP" }))

for _, mode in ipairs({ "n", "i" }) do
	common.which_key_register({
		l = {
			name = "LSP",
			s = { "<cmd>LspStop<cr>", "Stop LSP" },
		},
	}, { mode = mode, prefix = leader })
end
