-- LunarVim's default keymaps and its <Space> menu. Keymaps are plain
-- vim.keymap.set with a desc; which-key only adds the group names
-- (lua/plugins/editor.lua), so every key works before which-key loads.
local map = function(mode, lhs, rhs, desc, extra)
	local o = vim.tbl_extend("force", { noremap = true, silent = true, desc = desc }, extra or {})
	vim.keymap.set(mode, lhs, rhs, o)
end

vim.cmd([[
  function! QuickFixToggle()
    if empty(filter(getwininfo(), 'v:val.quickfix'))
      copen
    else
      cclose
    endif
  endfunction
]])

-- Insert mode
map("i", "<A-j>", "<Esc>:m .+1<CR>==gi")
map("i", "<A-k>", "<Esc>:m .-2<CR>==gi")
map("i", "<A-Up>", "<C-\\><C-N><C-w>k")
map("i", "<A-Down>", "<C-\\><C-N><C-w>j")
map("i", "<A-Left>", "<C-\\><C-N><C-w>h")
map("i", "<A-Right>", "<C-\\><C-N><C-w>l")

-- Normal mode
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("n", "<C-Up>", ":resize -2<CR>")
map("n", "<C-Down>", ":resize +2<CR>")
map("n", "<C-Left>", ":vertical resize -2<CR>")
map("n", "<C-Right>", ":vertical resize +2<CR>")
if vim.fn.has("mac") == 1 then
	map("n", "<A-Up>", ":resize -2<CR>")
	map("n", "<A-Down>", ":resize +2<CR>")
	map("n", "<A-Left>", ":vertical resize -2<CR>")
	map("n", "<A-Right>", ":vertical resize +2<CR>")
end
map("n", "<A-j>", ":m .+1<CR>==")
map("n", "<A-k>", ":m .-2<CR>==")
map("n", "]q", ":cnext<CR>")
map("n", "[q", ":cprev<CR>")
map("n", "<C-q>", ":call QuickFixToggle()<CR>")

-- Terminal mode
vim.keymap.set("t", "<C-h>", "<C-\\><C-N><C-w>h", { silent = true })
vim.keymap.set("t", "<C-j>", "<C-\\><C-N><C-w>j", { silent = true })
vim.keymap.set("t", "<C-k>", "<C-\\><C-N><C-w>k", { silent = true })
vim.keymap.set("t", "<C-l>", "<C-\\><C-N><C-w>l", { silent = true })

-- Visual mode
map("v", "<", "<gv")
map("v", ">", ">gv")
map("x", "<A-j>", ":m '>+1<CR>gv-gv")
map("x", "<A-k>", ":m '<-2<CR>gv-gv")

-- Command mode
vim.keymap.set("c", "<C-j>", 'pumvisible() ? "\\<C-n>" : "\\<C-j>"', { expr = true, noremap = true })
vim.keymap.set("c", "<C-k>", 'pumvisible() ? "\\<C-p>" : "\\<C-k>"', { expr = true, noremap = true })

-- <Space> menu (LunarVim's which-key mappings) ---------------------------
local L = function(lhs, rhs, desc, mode) map(mode or "n", "<leader>" .. lhs, rhs, desc, { nowait = true }) end
local lazy_term = function() require("core.terminal").lazygit_toggle() end

L(";", "<cmd>Alpha<CR>", "Dashboard")
L("w", "<cmd>w!<CR>", "Save")
L("q", "<cmd>confirm q<CR>", "Quit")
L("c", "<cmd>BufferKill<CR>", "Close Buffer")
L("f", function() require("core.finders").find_project_files({ previewer = false }) end, "Find File")
L("h", "<cmd>nohlsearch<CR>", "No Highlight")
L("e", "<cmd>NvimTreeToggle<CR>", "Explorer")
-- "/" (comment) is set by the comment plugin spec, since its rhs depends on the choice.

-- Buffers
L("bj", "<cmd>BufferLinePick<cr>", "Jump")
L("bf", "<cmd>Telescope buffers previewer=false<cr>", "Find")
L("bb", "<cmd>BufferLineCyclePrev<cr>", "Previous")
L("bn", "<cmd>BufferLineCycleNext<cr>", "Next")
L("bW", "<cmd>noautocmd w<cr>", "Save without formatting (noautocmd)")
L("be", "<cmd>BufferLinePickClose<cr>", "Pick which buffer to close")
L("bh", "<cmd>BufferLineCloseLeft<cr>", "Close all to the left")
L("bl", "<cmd>BufferLineCloseRight<cr>", "Close all to the right")
L("bD", "<cmd>BufferLineSortByDirectory<cr>", "Sort by directory")
L("bL", "<cmd>BufferLineSortByExtension<cr>", "Sort by language")

-- Debug
L("dt", "<cmd>lua require'dap'.toggle_breakpoint()<cr>", "Toggle Breakpoint")
L("db", "<cmd>lua require'dap'.step_back()<cr>", "Step Back")
L("dc", "<cmd>lua require'dap'.continue()<cr>", "Continue")
L("dC", "<cmd>lua require'dap'.run_to_cursor()<cr>", "Run To Cursor")
L("dd", "<cmd>lua require'dap'.disconnect()<cr>", "Disconnect")
L("dg", "<cmd>lua require'dap'.session()<cr>", "Get Session")
L("di", "<cmd>lua require'dap'.step_into()<cr>", "Step Into")
L("do", "<cmd>lua require'dap'.step_over()<cr>", "Step Over")
L("du", "<cmd>lua require'dap'.step_out()<cr>", "Step Out")
L("dp", "<cmd>lua require'dap'.pause()<cr>", "Pause")
L("dr", "<cmd>lua require'dap'.repl.toggle()<cr>", "Toggle Repl")
L("ds", "<cmd>lua require'dap'.continue()<cr>", "Start")
L("dq", "<cmd>lua require'dap'.close()<cr>", "Quit")
L("dU", "<cmd>lua require'dapui'.toggle({reset = true})<cr>", "Toggle UI")

-- Plugins
L("pi", "<cmd>Lazy install<cr>", "Install")
L("ps", "<cmd>Lazy sync<cr>", "Sync")
L("pS", "<cmd>Lazy clear<cr>", "Status")
L("pc", "<cmd>Lazy clean<cr>", "Clean")
L("pu", "<cmd>Lazy update<cr>", "Update")
L("pp", "<cmd>Lazy profile<cr>", "Profile")
L("pl", "<cmd>Lazy log<cr>", "Log")
L("pd", "<cmd>Lazy debug<cr>", "Debug")

-- Git
L("gg", lazy_term, "Lazygit")
L("gj", "<cmd>lua require 'gitsigns'.nav_hunk('next', {navigation_message = false})<cr>", "Next Hunk")
L("gk", "<cmd>lua require 'gitsigns'.nav_hunk('prev', {navigation_message = false})<cr>", "Prev Hunk")
L("gl", "<cmd>lua require 'gitsigns'.blame_line()<cr>", "Blame")
L("gL", "<cmd>lua require 'gitsigns'.blame_line({full=true})<cr>", "Blame Line (full)")
L("gp", "<cmd>lua require 'gitsigns'.preview_hunk()<cr>", "Preview Hunk")
L("gr", "<cmd>lua require 'gitsigns'.reset_hunk()<cr>", "Reset Hunk")
L("gR", "<cmd>lua require 'gitsigns'.reset_buffer()<cr>", "Reset Buffer")
L("gs", "<cmd>lua require 'gitsigns'.stage_hunk()<cr>", "Stage Hunk")
L("gu", "<cmd>lua require 'gitsigns'.undo_stage_hunk()<cr>", "Undo Stage Hunk")
L("go", "<cmd>Telescope git_status<cr>", "Open changed file")
L("gb", "<cmd>Telescope git_branches<cr>", "Checkout branch")
L("gc", "<cmd>Telescope git_commits<cr>", "Checkout commit")
L("gC", "<cmd>Telescope git_bcommits<cr>", "Checkout commit(for current file)")
L("gd", "<cmd>Gitsigns diffthis HEAD<cr>", "Git Diff")
L("gr", "<cmd>Gitsigns reset_hunk<cr>", "Reset Hunk", "v")
L("gs", "<cmd>Gitsigns stage_hunk<cr>", "Stage Hunk", "v")

-- LSP
L("la", "<cmd>lua vim.lsp.buf.code_action()<cr>", "Code Action")
L("la", "<cmd>lua vim.lsp.buf.code_action()<cr>", "Code Action", "v")
L("ld", "<cmd>Telescope diagnostics bufnr=0 theme=get_ivy<cr>", "Buffer Diagnostics")
L("lw", "<cmd>Telescope diagnostics<cr>", "Diagnostics")
L("lf", function() require("core.lsp").format() end, "Format")
L("li", "<cmd>LspInfo<cr>", "Info")
L("lI", "<cmd>Mason<cr>", "Mason Info")
L("lj", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next Diagnostic")
L("lk", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Prev Diagnostic")
L("ll", "<cmd>lua vim.lsp.codelens.run()<cr>", "CodeLens Action")
L("lq", "<cmd>lua vim.diagnostic.setloclist()<cr>", "Quickfix")
L("lr", "<cmd>lua vim.lsp.buf.rename()<cr>", "Rename")
L("ls", "<cmd>Telescope lsp_document_symbols<cr>", "Document Symbols")
L("lS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", "Workspace Symbols")
L("le", "<cmd>Telescope quickfix<cr>", "Telescope Quickfix")

-- Config (was "+LunarVim"; the LunarVim-only entries are gone)
local cfg = vim.fn.stdpath("config")
L("Lc", "<cmd>edit " .. cfg .. "/init.lua<cr>", "Edit init.lua")
L("Lf", function() require("telescope.builtin").find_files({ cwd = cfg }) end, "Find config files")
L("Lg", function() require("telescope.builtin").live_grep({ cwd = cfg }) end, "Grep config files")
L("Lk", "<cmd>Telescope keymaps<cr>", "View keymappings")
L("Lll", "<cmd>lua vim.fn.execute('edit ' .. vim.lsp.log.get_filename())<cr>", "Open the LSP logfile")
L("LlN", "<cmd>edit $NVIM_LOG_FILE<cr>", "Open the Neovim logfile")

-- Search
L("sb", "<cmd>Telescope git_branches<cr>", "Checkout branch")
L("sc", "<cmd>Telescope colorscheme<cr>", "Colorscheme")
L("sf", "<cmd>Telescope find_files<cr>", "Find File")
L("sh", "<cmd>Telescope help_tags<cr>", "Find Help")
L("sH", "<cmd>Telescope highlights<cr>", "Find highlight groups")
L("sM", "<cmd>Telescope man_pages<cr>", "Man Pages")
L("sr", "<cmd>Telescope oldfiles<cr>", "Open Recent File")
L("sR", "<cmd>Telescope registers<cr>", "Registers")
L("st", "<cmd>Telescope live_grep<cr>", "Text")
L("sk", "<cmd>Telescope keymaps<cr>", "Keymaps")
L("sC", "<cmd>Telescope commands<cr>", "Commands")
L("sl", "<cmd>Telescope resume<cr>", "Resume last search")
L("sp", "<cmd>lua require('telescope.builtin').colorscheme({enable_preview = true})<cr>", "Colorscheme with Preview")

-- Treesitter
L("Ti", "<cmd>checkhealth nvim-treesitter<cr>", "Info")

-- Which-key group names for the menu above (used once which-key loads).
return {
	groups = {
		{ "<leader>b", group = "Buffers" },
		{ "<leader>d", group = "Debug" },
		{ "<leader>p", group = "Plugins" },
		{ "<leader>g", group = "Git", mode = { "n", "v" } },
		{ "<leader>l", group = "LSP", mode = { "n", "v" } },
		{ "<leader>L", group = "+Config" },
		{ "<leader>Ll", group = "+logs" },
		{ "<leader>s", group = "Search" },
		{ "<leader>T", group = "Treesitter" },
	},
}
