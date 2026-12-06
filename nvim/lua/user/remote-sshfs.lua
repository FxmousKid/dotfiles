require("remote-sshfs").setup({
	log = { enabled = #vim.api.nvim_list_uis() > 0, types = { all = true } },
})
