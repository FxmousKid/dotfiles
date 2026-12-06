require("codesnap").setup({
	show_line_number = true,
	snapshot_config = {
		watermark = { content = "github.com/fxmouskid", font_family = "Arial" },
		code_config = { breadcrumbs = { enable = true } },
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
