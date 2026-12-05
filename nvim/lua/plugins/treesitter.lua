-- Treesitter on nvim-treesitter's `main` branch (the old `master` branch
-- LunarVim pinned errors on Neovim 0.11+). Highlighting and indentation now
-- come from Neovim itself; the plugin installs parsers and ships queries.
-- Like LunarVim (auto_install = true), a missing parser is installed the first
-- time you open that filetype.
local ensure = { "comment", "markdown_inline", "regex", "c", "cpp", "lua", "bash" }
local no_highlight = { latex = true } -- LunarVim: vimtex highlights LaTeX
local no_indent = { yaml = true, python = true }

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- `main` must not be lazy-loaded; it only sets up queries
		build = ":TSUpdate",
		config = function()
			local ts = require("nvim-treesitter")
			local installed = {}
			for _, lang in ipairs(ts.get_installed()) do
				installed[lang] = true
			end
			local missing = vim.tbl_filter(function(l) return not installed[l] end, ensure)
			if #missing > 0 then
				ts.install(missing)
			end
			local available
			local function start(buf, lang)
				if not no_highlight[lang] and not vim.b[buf].bigfile_disable_treesitter then
					pcall(vim.treesitter.start, buf, lang)
				end
				if not no_indent[lang] then
					vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("core_treesitter", { clear = true }),
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang then
						return
					end
					if vim.treesitter.language.add(lang) then
						start(args.buf, lang)
						return
					end
					available = available or ts.get_available()
					if vim.tbl_contains(available, lang) then
						ts.install({ lang }):await(function()
							if vim.api.nvim_buf_is_valid(args.buf) then
								start(args.buf, lang)
							end
						end)
					end
				end,
			})
		end,
	},
}
