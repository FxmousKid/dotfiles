-- Also for zsh files.
return {
	filetypes = { "bash", "sh", "zsh" },
	settings = {
		bashIde = {
			globPattern = vim.env.GLOB_PATTERN or "*@(.sh|.inc|.bash|.command|.zsh|.bashrc|.bash_profile|.profile|.zshrc|.zprofile|.zlogin|.zlogout)",
		},
	},
}
