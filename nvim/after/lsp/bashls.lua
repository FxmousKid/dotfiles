-- bash-language-server, also for zsh files (was ftplugin/sh.lua).
return {
	cmd = { "bash-language-server", "start" },
	filetypes = { "bash", "sh", "zsh" },
	root_markers = { ".git" },
	settings = {
		bashIde = {
			globPattern = vim.env.GLOB_PATTERN or "*@(.sh|.inc|.bash|.command|.zsh|.bashrc|.bash_profile|.profile|.zshrc|.zprofile|.zlogin|.zlogout)",
		},
	},
}
