-- Completion and snippets. core/choices.lua picks blink.cmp or nvim-cmp; both
-- use LunarVim's keys, menu layout (kind icon, word, source) and borders.
local icons = require("core.icons")
local choices = require("core.choices")

local source_names = {
	lsp = "(LSP)", nvim_lsp = "(LSP)", path = "(Path)", snippets = "(Snippet)", luasnip = "(Snippet)",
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

return {
	{
		"L3MON4D3/LuaSnip",
		event = "InsertEnter",
		dependencies = { "rafamadriz/friendly-snippets" },
		config = luasnip_config,
	},
	{ "rafamadriz/friendly-snippets", lazy = true },

	-- blink.cmp ------------------------------------------------------------
	{
		"saghen/blink.cmp",
		cond = choices.completion == "blink",
		version = "1.*", -- prebuilt Rust fuzzy matcher
		event = { "InsertEnter", "CmdlineEnter" },
		dependencies = { "L3MON4D3/LuaSnip" },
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

	-- nvim-cmp (LunarVim's exact setup) -----------------------------------
	{
		"hrsh7th/nvim-cmp",
		cond = choices.completion == "cmp",
		event = { "InsertEnter", "CmdlineEnter" },
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"saadparwaiz1/cmp_luasnip",
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"L3MON4D3/LuaSnip",
		},
		config = function()
			local cmp = require("cmp")
			local luasnip = require("luasnip")
			local types = require("cmp.types.cmp")
			local has_words_before = function()
				local line, col = unpack(vim.api.nvim_win_get_cursor(0))
				return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
			end
			cmp.setup({
				enabled = function() return vim.bo.buftype ~= "prompt" end,
				confirm_opts = { behavior = types.ConfirmBehavior.Replace, select = false },
				completion = { keyword_length = 1 },
				experimental = { ghost_text = false, native_menu = false },
				formatting = {
					fields = { "kind", "abbr", "menu" },
					format = function(entry, item)
						item.kind = icons.kind[item.kind]
						item.menu = source_names[entry.source.name]
						item.dup = ({ buffer = 1, path = 1, nvim_lsp = 0, luasnip = 1 })[entry.source.name] or 0
						return item
					end,
				},
				snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
				window = { completion = cmp.config.window.bordered(), documentation = cmp.config.window.bordered() },
				sources = {
					{ name = "lazydev", group_index = 0 },
					{
						name = "nvim_lsp",
						entry_filter = function(entry, ctx)
							local kind = require("cmp.types.lsp").CompletionItemKind[entry:get_kind()]
							return not (kind == "Snippet" and ctx.prev_context.filetype == "java")
						end,
					},
					{ name = "path" },
					{ name = "luasnip" },
					{ name = "buffer" },
				},
				mapping = cmp.mapping.preset.insert({
					["<C-k>"] = cmp.mapping(cmp.mapping.select_prev_item(), { "i", "c" }),
					["<C-j>"] = cmp.mapping(cmp.mapping.select_next_item(), { "i", "c" }),
					["<Down>"] = cmp.mapping(cmp.mapping.select_next_item({ behavior = types.SelectBehavior.Select }), { "i" }),
					["<Up>"] = cmp.mapping(cmp.mapping.select_prev_item({ behavior = types.SelectBehavior.Select }), { "i" }),
					["<C-d>"] = cmp.mapping.scroll_docs(-4),
					["<C-f>"] = cmp.mapping.scroll_docs(4),
					["<C-y>"] = cmp.mapping({
						i = cmp.mapping.confirm({ behavior = types.ConfirmBehavior.Replace, select = false }),
						c = function(fallback)
							if cmp.visible() then
								cmp.confirm({ behavior = types.ConfirmBehavior.Replace, select = false })
							else
								fallback()
							end
						end,
					}),
					["<Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_next_item()
						elseif luasnip.expand_or_locally_jumpable() then
							luasnip.expand_or_jump()
						elseif has_words_before() then
							fallback()
						else
							fallback()
						end
					end, { "i", "s" }),
					["<S-Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_prev_item()
						elseif luasnip.jumpable(-1) then
							luasnip.jump(-1)
						else
							fallback()
						end
					end, { "i", "s" }),
					["<C-Space>"] = cmp.mapping.complete(),
					["<C-e>"] = cmp.mapping.abort(),
					["<CR>"] = cmp.mapping(function(fallback)
						if cmp.visible() and cmp.confirm({ behavior = types.ConfirmBehavior.Insert, select = false }) then
							return
						end
						fallback()
					end),
				}),
			})
		end,
	},
}
