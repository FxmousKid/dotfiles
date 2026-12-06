local common = require("keymaps.common")

for key, picker in pairs({
	f = { "find_files", "Find Files" },
	l = { "live_grep", "Live Grep" },
	g = { "git_files", "Git Files" },
	b = { "buffers", "Buffers" },
	h = { "help_tags", "Help Tags" },
	s = { "lsp_document_symbols", "Document Symbols" },
	r = { "lsp_references", "References" },
	d = { "lsp_definitions", "Definitions" },
	i = { "lsp_implementations", "Implementations" },
	p = { "projects", "Projects" },
	c = { "file_browser path=%:p:h select_buffer=true", "File Browser" },
}) do
	vim.keymap.set("n", "<Space>t" .. key, "<cmd>Telescope " .. picker[1] .. "<cr>", { silent = true, desc = picker[2] })
end

common.which_key_add({ { "<Space>t", group = "Telescope" } })
