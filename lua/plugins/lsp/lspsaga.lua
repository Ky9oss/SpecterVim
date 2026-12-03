if vim.g.use_lsp == 1 then
	return {
		"nvimdev/lspsaga.nvim",
		lazy = true,
		event = { "BufEnter" },
		opts = {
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
		},
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"nvim-tree/nvim-web-devicons",
		},
	}
else
	return {}
end
