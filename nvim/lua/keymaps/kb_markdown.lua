vim.keymap.set({ "n", "i" }, "\\p", "<cmd>noh<cr>", { silent = true, desc = "Clear Search Highlight" })
vim.keymap.set({ "n", "i" }, "\\-", "<cmd>Markview toggle<cr>", { silent = true, desc = "Toggle Markdown Preview" })
