local common = require("keymaps.common")
local leader = common.personal_leader

vim.keymap.set({ "n", "i" }, leader .. "p", function() vim.cmd.noh() end,
	vim.tbl_extend("force", common.keymap_opts, { desc = "Clear Search Highlight" }))
-- markview.nvim renders markdown in the buffer; this toggles it. (It used to
-- call :MarkdownPreviewToggle, from a plugin that wasn't installed.)
vim.keymap.set({ "n", "i" }, leader .. "-", "<cmd>Markview toggle<cr>",
	vim.tbl_extend("force", common.keymap_opts, { desc = "Toggle Markdown Preview" }))

for _, mode in ipairs({ "n", "i" }) do
	common.which_key_register({
		["-"] = { "<cmd>Markview toggle<cr>", "Toggle Markdown Preview" },
		p = { "<cmd>noh<cr>", "Clear Search Highlight" },
	}, { mode = mode, prefix = leader })
end
