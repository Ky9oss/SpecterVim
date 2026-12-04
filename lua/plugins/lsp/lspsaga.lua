if vim.g.use_lsp == 1 then
	return {
		"nvimdev/lspsaga.nvim",
		lazy = true,
		event = { "BufEnter" },
		opts = {
			ui = {
				winbar_prefix = "",
				border = "rounded",
				devicon = true,
				foldericon = true,
				title = true,
				expand = "⊞",
				collapse = "⊟",
				code_action = "", -- code_action = '💡',
				lines = { "┗", "┣", "┃", "━", "┏" },
				kind = nil,
				button = { "", "" },
				imp_sign = "󰳛 ",
				use_nerd = true,
			},
			lightbulb = {
				enable = false,
			},
			outline = {
				enable = false,
			},
			rename = {
				enable = false,
			},
			diagnostic = {
				enable = false,
			},
			callhierarchy = {
				enable = false,
			},
			code_action = {
				enable = false,
			},
			definition = {
				enable = false,
			},
			finder = {
				enable = false,
			},
			interface = {
				enable = false,
			},
			beacon = {
				enable = false,
			},
			floaterm = {
				enable = false,
			},
			scroll_preview = {
				enable = false,
			},
		},
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"nvim-tree/nvim-web-devicons",
		},
	}
else
	return {}
end
