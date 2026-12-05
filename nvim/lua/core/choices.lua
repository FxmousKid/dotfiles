-- One switch per change that has both a LunarVim version and a modern
-- replacement. Each one has a tab in reports/nvim-migration/index.html.
-- Once you've chosen, the losing branch can be deleted.
return {
	-- "native":  Neovim's built-in gc/gcc + ts-comments.nvim for embedded languages
	-- "comment": Comment.nvim, LunarVim's config (also gb/gbc block comments, gcA)
	comment = "comment",
}
