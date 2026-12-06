local common = require("keymaps.common")

vim.keymap.set({ "n", "i" }, "\\ls", "<cmd>LspStop<cr>", { silent = true, desc = "Stop LSP" })

common.which_key_add({ { "\\l", group = "LSP", mode = { "n", "i" } } })
