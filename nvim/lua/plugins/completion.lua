-- Completion and snippets: blink.cmp with LunarVim's keys, menu layout (kind
-- icon, word, source) and borders. Its colors are nvim-cmp's: see
-- blink_highlights below.
local icons = require("core.icons")

local source_names = {
	lsp = "(LSP)", path = "(Path)", snippets = "(Snippet)",
	buffer = "(Buffer)", lazydev = "(LSP)", copilot = "(Copilot)", emoji = "(Emoji)", calc = "(Calc)",
}

local function luasnip_config()
	require("luasnip.loaders.from_lua").lazy_load()
	local paths = { vim.fn.stdpath("data") .. "/lazy/friendly-snippets" }
	local user_snippets = vim.fn.stdpath("config") .. "/snippets"
	if vim.fn.isdirectory(user_snippets) == 1 then
		table.insert(paths, user_snippets)
	end
	require("luasnip.loaders.from_vscode").lazy_load({ paths = paths })
	require("luasnip.loaders.from_snipmate").lazy_load()
end

-- LunarVim's nvim-cmp menu, in blink's highlight groups: the theme colors
-- nvim-cmp's groups (one color per kind, matched letters in blue, source in
-- grey), and nvim-cmp's bordered window drew the menu on the editor background
-- with a FloatBorder border and a Visual selection. Blink's own defaults are
-- one color for every kind on Pmenu. Re-linked on every colorscheme change.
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
		-- a kind the theme leaves uncolored keeps the plain text color, as in nvim-cmp
		local group = "CmpItemKind" .. kind
		link("BlinkCmpKind" .. kind, vim.fn.hlexists(group) == 1 and group or "CmpItemAbbr")
	end
end

return {
	{
		"L3MON4D3/LuaSnip",
		event = "InsertEnter",
		dependencies = { "rafamadriz/friendly-snippets" },
		config = luasnip_config,
	},
	{ "rafamadriz/friendly-snippets", lazy = true },

	{
		"saghen/blink.cmp",
		version = "1.*", -- prebuilt Rust fuzzy matcher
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
				-- LunarVim's <CR>: accept only an item you selected, else newline.
				["<CR>"] = { "accept", "fallback" },
			},
			completion = {
				-- LunarVim: nothing preselected (confirm_opts.select = false)
				list = { selection = { preselect = false, auto_insert = true } },
				accept = { auto_brackets = { enabled = true } },
				menu = {
					border = "rounded",
					draw = {
						columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "source_name" } },
						components = {
							source_name = {
								text = function(ctx) return source_names[ctx.source_id] or ("(" .. ctx.source_name .. ")") end,
							},
						},
					},
				},
				documentation = { auto_show = true, auto_show_delay_ms = 0, window = { border = "rounded" } },
				ghost_text = { enabled = false },
			},
			appearance = { kind_icons = icons.kind, nerd_font_variant = "mono" },
			sources = {
				default = { "lazydev", "lsp", "path", "snippets", "buffer" },
				providers = {
					lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
				},
			},
			cmdline = { enabled = false }, -- LunarVim: cmdline completion off
			signature = { enabled = false }, -- noice shows signature help
			fuzzy = { implementation = "prefer_rust_with_warning" },
		},
	},
}
