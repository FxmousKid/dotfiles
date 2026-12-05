-- codesnap.nvim v2 (your fork). Tabs render at the buffer's 'tabstop', so the
-- tab width each filetype sets in ftplugin/ carries over to the picture; set
-- tab_size = <n> here to force one width everywhere.
require("codesnap").setup({
	show_line_number = true,
	snapshot_config = {
		watermark = { content = "github.com/fxmouskid", font_family = "Arial" },
		code_config = { breadcrumbs = { enable = true } },
		-- v1's "dusk" background
		background = {
			start = { x = 0, y = 0 },
			["end"] = { x = "max", y = 0 },
			stops = {
				{ position = 0.22, color = "#FF626E" },
				{ position = 0.95, color = "#FFBE71" },
			},
		},
	},
})
