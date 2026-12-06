local common = require("keymaps.common")

vim.keymap.set({ "n", "i" }, "\\ad", "<cmd>Copilot disable<cr>", { silent = true, desc = "Disable Copilot" })
vim.keymap.set({ "n", "i" }, "\\ae", "<cmd>Copilot enable<cr>", { silent = true, desc = "Enable Copilot" })

common.which_key_add({ { "\\a", group = "Copilot", mode = { "n", "i" } } })
