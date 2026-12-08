-- custom
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.copy_to_system = 1 -- duplicate 'y' in keymaps.lua
vim.g.clangd = 1 -- enable clangd lsp OR use ctags without lsp (1 or 0)
vim.g.debug = false -- enable debug
vim.g.nvim_tree_moved = 0 -- nvim_tree has moved from left to right (1 or 0)
vim.g.fix_osc52 = 1 -- set this when copy osc52 have some troubles
vim.g.use_lsp = 1
vim.g.is_windows = vim.fn.has("win32")

-- global
vim.g.health = { style = "float" }
vim.g.root_markers = {
  -- lua
	".luarc.json",
	".luarc.jsonc",
	".luacheckrc",
	".stylua.toml",

  -- specter
	"specterv.toml",
	".r00t_here",

  -- git
	".git",
	"package.json",

  -- rust
	"Cargo.toml",

  -- cs
	"*.sln",
}

-- for windows
if vim.g.is_windows == 1 then
	vim.g.debug = true -- enable debug
end

-- vim.g.profiler = 0 -- a neovim lua profiler with Snacks.nvim

if vim.env.TMUX == nil or vim.env.TMUX == "" then
	if vim.g.fix_osc52 == 0 then
		vim.g.clipboard = {
			name = "OSC 52",
			copy = {
				["+"] = require("vim.ui.clipboard.osc52").copy("+"),
				["*"] = require("vim.ui.clipboard.osc52").copy("*"),
			},
			paste = {
				["+"] = require("vim.ui.clipboard.osc52").paste("+"),
				["*"] = require("vim.ui.clipboard.osc52").paste("*"),
			},
		}
	else -- TODO:
		--  find out what happens to osc52
		--  find a way to fix osc52 when not in tmux
		vim.g.copy_to_system = 0
	end
else
	-- This was valid until I upgraded Debian from 12 to 13. :-(

	vim.g.clipboard = {
		name = "tmux-osc52-fallback",
		copy = {
			["+"] = { "tmux", "load-buffer", "-w", "-" },
			["*"] = { "tmux", "load-buffer", "-w", "-" },
		},
		paste = {
			["+"] = { "tmux", "save-buffer", "-" },
			["*"] = { "tmux", "save-buffer", "-" },
		},
		cache_enabled = true,
	}

	if vim.g.fix_osc52 == 1 then
		local command = vim.fn.stdpath("config") .. "/scripts/osc52/osc52-fixed.sh"

		vim.g.clipboard = {
			name = "tmux-osc52-fixed",

			-- neovim -> stdin-pipe -> command
			copy = {
				["+"] = { command },
				["*"] = { command },
			},
			paste = {
				["+"] = { "tmux", "save-buffer", "-" },
				["*"] = { "tmux", "save-buffer", "-" },
			},
			cache_enabled = true,
		}
	end
end

shada_path = vim.fn.stdpath("cache") .. "/shada"

vim.opt.termguicolors = true
vim.opt.expandtab = true
vim.opt.number = true
vim.opt.laststatus = 3
vim.opt.encoding = "UTF-8"
vim.opt.undodir = "~/.local/share/nvim/"
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true

-- '0 to prevent jumplist from overwriting each other
-- s100 means any file smaller than 100kb will share successfully
vim.opt.shada = "'0,<1000,s100,:0,n" .. shada_path

vim.o.autoread = true
vim.opt.tags = nil
vim.opt.equalalways = false -- auto resize windows
vim.opt.winwidth = 35 -- expected width
vim.opt.winminwidth = 30 -- min width

-- fold
vim.opt.foldenable = true
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "nvim_treesitter#foldexpr()"
-- vim.opt.foldmethod = "indent"
-- vim.opt.foldlevel = 99

-- vim.opt.jumpoptions = "stack,view,clean"
-- vim.opt.tags = "tagfiles/**/tags"

-- CRLF to LF
vim.opt.fileformats = { "unix", "dos" }
vim.opt.fileformat = "unix"
vim.opt.fixendofline = false

-- treesitter
vim.filetype.add({
	extension = {
		ASM = "asm", -- *.ASM → asm
		INC = "asm",
		inc = "asm",
		m4 = "autotools",
		info = "info",
	},
})

if vim.g.is_windows ~= 1 then -- Linux
	vim.treesitter.language.add("asm", {
		path = vim.fn.stdpath("config") .. "/parser/asm.so",
	})
end

-- diagnostic
vim.diagnostic.config({
	signs = {
		severity = { min = vim.diagnostic.severity.WARN },
	},
})

require("utils.debug")

require("config.env")
require("config.lazy")
require("config.keymaps")
require("config.commands")
require("config.autocmds")
require("config.lsp")

require("utils.git").git_auto_update()

-- Color
vim.api.nvim_set_hl(0, "WinSeparator", {
	fg = "#565f89",
	bg = "NONE",
})

vim.api.nvim_set_hl(0, "VertSplit", {
	fg = "#565f89",
	bg = "NONE",
})

-- Global Highlight
vim.api.nvim_set_hl(0, "MyNote", { fg = "#FFA500", bg = "NONE", italic = true })
vim.api.nvim_create_autocmd({ "WinEnter" }, {
	pattern = "*",
	callback = function()
		if vim.w.my_note_match_id then
			-- pcall(vim.fn.matchdelete, vim.w.my_note_match_id)
			return
		end

		local pattern = "Ky9:"
		vim.w.my_note_match_id = vim.fn.matchadd("MyNote", pattern, 100)
	end,
})
