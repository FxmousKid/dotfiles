local icons = require("core.icons")

local source_names = { lsp = "(LSP)", lazydev = "(LSP)", path = "(Path)", snippets = "(Snippet)", buffer = "(Buffer)" }

-- Color the menu through nvim-cmp's highlight groups, which the colorscheme styles.
local function blink_highlights()
	local link = function(from, to) vim.api.nvim_set_hl(0, from, { link = to }) end
	for from, to in pairs({
		BlinkCmpMenu = "Normal", BlinkCmpMenuBorder = "FloatBorder", BlinkCmpMenuSelection = "Visual",
		BlinkCmpDoc = "Normal", BlinkCmpDocBorder = "FloatBorder", BlinkCmpDocSeparator = "FloatBorder",
		BlinkCmpLabel = "CmpItemAbbr", BlinkCmpLabelMatch = "CmpItemAbbrMatch",
		BlinkCmpLabelDeprecated = "CmpItemAbbrDeprecated",
		BlinkCmpLabelDetail = "CmpItemMenu", BlinkCmpLabelDescription = "CmpItemMenu", BlinkCmpSource = "CmpItemMenu",
	}) do
		link(from, to)
	end
	for _, kind in ipairs(require("blink.cmp.types").CompletionItemKind) do
		local group = "CmpItemKind" .. kind
		link("BlinkCmpKind" .. kind, vim.fn.hlexists(group) == 1 and group or "CmpItemAbbr")
	end
end

return {
	{
		"L3MON4D3/LuaSnip",
		event = "InsertEnter",
		dependencies = { "rafamadriz/friendly-snippets" },
		config = function()
			require("luasnip.loaders.from_vscode").lazy_load({ paths = { vim.fn.stdpath("data") .. "/lazy/friendly-snippets" } })
		end,
	},

	{
		"saghen/blink.cmp",
		version = "1.*", -- release tags ship the prebuilt fuzzy matcher
		event = { "InsertEnter", "CmdlineEnter" },
		dependencies = { "L3MON4D3/LuaSnip" },
		config = function(_, opts)
			require("blink.cmp").setup(opts)
			blink_highlights()
			vim.api.nvim_create_autocmd("ColorScheme", {
				group = vim.api.nvim_create_augroup("_blink_cmp_colors", { clear = true }),
				callback = blink_highlights,
			})
		end,
		opts = {
			snippets = { preset = "luasnip" },
			fuzzy = { implementation = "prefer_rust" }, -- Lua matcher where no prebuilt binary exists
			keymap = {
				preset = "none",
				["<C-k>"] = { "select_prev", "fallback" },
				["<C-j>"] = { "select_next", "fallback" },
				["<Up>"] = { "select_prev", "fallback" },
				["<Down>"] = { "select_next", "fallback" },
				["<C-d>"] = { "scroll_documentation_up", "fallback" },
				["<C-f>"] = { "scroll_documentation_down", "fallback" },
				["<C-y>"] = { "select_and_accept", "fallback" },
				["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
				["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
				["<C-Space>"] = { "show", "fallback" },
				["<C-e>"] = { "hide", "fallback" },
				["<CR>"] = { "accept", "fallback" },
			},
			completion = {
				list = { selection = { preselect = false, auto_insert = true } },
				menu = {
					border = "rounded",
					draw = {
						columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "source_name" } },
						components = {
							source_name = { text = function(ctx) return source_names[ctx.source_id] end },
						},
					},
				},
				documentation = { auto_show = true, auto_show_delay_ms = 0, window = { border = "rounded" } },
			},
			appearance = { kind_icons = icons.kind },
			sources = {
				default = { "lazydev", "lsp", "path", "snippets", "buffer" },
				providers = {
					lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
				},
			},
			cmdline = { enabled = false },
		},
	},
}
