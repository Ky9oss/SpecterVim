return {
	"hrsh7th/nvim-cmp",
	event = { "BufNew" },
	lazy = true,
	dependencies = {
		"L3MON4D3/LuaSnip",
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-nvim-lsp-signature-help",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-buffer",
	},
	config = function()
		local luasnip = require("luasnip")
		local cmp = require("cmp")

		require("cmp.c").register_c_headers()
		require("cmp.luasnip").register_luasnip()

		-- Global setup
		cmp.setup({
			snippet = {
				expand = function(args)
					require("luasnip").lsp_expand(args.body)
				end,
			},
			mapping = {
				["<C-n>"] = cmp.mapping(function(fallback)
					debug_print("nvim-cmp: C-n", 1)
					if cmp.visible() then
						cmp.select_next_item()
					elseif luasnip.locally_jumpable(1) then
						luasnip.jump(1)
					else
						fallback()
					end
				end),
				["<C-p>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_prev_item()
					elseif luasnip.locally_jumpable(-1) then
						luasnip.jump(-1)
					else
						fallback()
					end
				end),
				["<C-e>"] = cmp.mapping.abort(),
				["<CR>"] = cmp.mapping(function(fallback)
					if cmp.get_active_entry() then
						if cmp.visible() then
							if luasnip.expandable() then
								luasnip.expand()
							else
								cmp.confirm({
									behavior = cmp.ConfirmBehavior.Insert,
									select = false,
								})
							end
						else
							fallback()
						end
					else
						fallback()
					end
				end),
			},
			sources = {
				{ name = require("cmp.luasnip").source_name },
				{ name = "nvim_lsp", keyword_length = 3 }, -- from language server
				{ name = "nvim_lsp_signature_help" }, -- display function signatures with current parameter emphasized
				{ name = "nvim_lua", keyword_length = 2 }, -- complete neovim's Lua runtime API such vim.lsp.*
				{ name = "buffer", keyword_length = 2 }, -- source current buffer
				{ name = "path" }, -- file paths
			},
			window = {
				completion = cmp.config.window.bordered(),
				documentation = cmp.config.window.bordered(),
			},
			formatting = {
				fields = { "menu", "abbr", "kind" },
				format = function(entry, item)
					local menu_icon = {
						nvim_lsp = "λ",
						buffer = "Ω",
						path = "🖫",
					}
					item.menu = menu_icon[entry.source.name]
					return item
				end,
			},
		})

		-- setup priority: filetype > global
		cmp.setup.filetype("c", {
			sources = cmp.config.sources({
				{ name = require("cmp.c").source_name, priority = 100 },
				{ name = require("cmp.luasnip").source_name, priority = 10 },
				{
					name = "nvim_lsp",
					keyword_length = 3,
					priority = 20,
					option = {
						ctags_lsp = {
							keyword_pattern = [=[[\k\+]]=],
						},
					},
				},
				{ name = "path", priority = 5 }, -- file paths
				{ name = "buffer", keyword_length = 2, priority = 1 },
			}),
		})

		cmp.setup.filetype("cpp", {
			sources = cmp.config.sources({
				{ name = require("cmp.c").source_name, priority = 100 },
				{
					name = require("cmp.luasnip").source_name,
					priority = 10,
					option = {
						ctags_lsp = {
							keyword_pattern = [=[[\k\+]]=],
						},
					},
				},
				{ name = "nvim_lsp", keyword_length = 2, priority = 20 },
				{ name = "path", priority = 5 }, -- file paths
				{ name = "buffer", keyword_length = 2, priority = 1 },
			}),
		})
	end,
}
