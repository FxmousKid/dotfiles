local common = require("keymaps.common")

vim.keymap.set("n", "\\hx", ":%!xxd<cr>", { silent = true, desc = "Convert to Hex" })
vim.keymap.set("n", "\\hX", ":%!xxd -r<cr>", { silent = true, desc = "Convert from Hex" })

common.which_key_add({ { "\\h", group = "Hex" } })
