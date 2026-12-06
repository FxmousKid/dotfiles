local map = function(lhs, rhs, desc) vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc }) end

map("<C-d>", "<C-d>zz", "Scroll Down")
map("<C-u>", "<C-u>zz", "Scroll Up")
map("<C-b>", "<C-b>zz", "Page Up")
map("<C-f>", "<C-f>zz", "Page Down")

map("gd", vim.lsp.buf.definition, "Go to LSP definition")
map("gv", "<C-]>", "Go to tag definition")
map("gV", "<C-W>v<C-]>", "Go to tag in vertical split")
map("gS", "<C-W>s<C-]>", "Go to tag in horizontal split")
