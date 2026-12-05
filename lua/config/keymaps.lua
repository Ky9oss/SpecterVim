require("utils.buffer")
require("utils.shell")
require("utils.debug")

-- Copy
if vim.g.copy_to_system == 1 then
	vim.keymap.set("n", "gy", '"+y')
	vim.keymap.set("n", "gY", '"+Y')
	vim.keymap.set("v", "gy", '"+y')
	vim.keymap.set("v", "gY", '"+Y')
	vim.keymap.set("n", "gp", '"+p')
	vim.keymap.set("n", "gP", '"+P')
end

-- Insert/Command Mode: Left, Right, Down, Up
vim.keymap.set("i", "<C-h>", "<Left>", { noremap = true, silent = true })
vim.keymap.set("i", "<C-j>", "<Down>", { noremap = true, silent = true })
vim.keymap.set("i", "<C-k>", "<Up>", { noremap = true, silent = true })
vim.keymap.set("i", "<C-l>", "<Right>", { noremap = true, silent = true })

-- TODO: Fix bug: empty output in Command-Mode
vim.keymap.set("c", "<C-h>", "<Left>", { noremap = true, silent = true })
vim.keymap.set("c", "<C-j>", "<Down>", { noremap = true, silent = true })
vim.keymap.set("c", "<C-k>", "<Up>", { noremap = true, silent = true })
vim.keymap.set("c", "<C-l>", "<Right>", { noremap = true, silent = true })

-- Hover action: Use signature_help in csharp with roslyn; Otherwise use LspSaga's hover
vim.keymap.set("n", "K", function()
	local filetype = vim.bo[vim.api.nvim_get_current_buf()].filetype
	if filetype == "cs" then
		local mark = vim.api.nvim_win_get_cursor(0)

		vim.cmd.normal({ bang = true, args = { 'vf)"cy' } })
		local copied = vim.fn.getreg("c")
		local _, count = copied:gsub("%(", "")

		if count > 0 then
			local cmd = "f)"
			if count > 1 then
				for _ = 1, count - 1 do
					cmd = cmd .. ";"
				end
			end
			vim.cmd.normal({ bang = true, args = { cmd } })
			vim.lsp.buf.signature_help()
		end

		vim.fn.setreg("c", {}) -- clean "c
		vim.api.nvim_win_set_cursor(0, mark)
	else
		vim.cmd("Lspsaga hover_doc")
	end
end, { noremap = true, silent = true })

vim.keymap.set("n", "<C-w><C-x>", function()
	vim.cmd([[
     execute "normal! \<C-w>s"
  ]])
end, { noremap = true, silent = true })

vim.keymap.set("n", "<C-w><C-y>", function()
	vim.cmd([[
     execute "normal! \<C-w>v"
  ]])
end, { noremap = true, silent = true })

-- NvimTree
vim.keymap.set("n", "<leader>to", "<cmd>NvimTreeOpen<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "<leader>tc", "<cmd>NvimTreeClose<CR>", { noremap = true, silent = true })

-- Obsession
vim.keymap.set("n", "<leader>ql", "<cmd>source Session.vim<CR>", { noremap = true, silent = true })

-- Close all vim.notify
vim.keymap.set("n", "<leader>ca", "<cmd>NoiceDismiss<CR>", { noremap = true, silent = true })

-- Search current word
vim.keymap.set("n", "<leader>cw", "<cmd>SearchCurrentWord<CR>", { noremap = true, silent = true })

-- todo-comments
vim.keymap.set("n", "<leader>to", function()
	if vim.g.project_root_path then
		vim.cmd("TodoQuickFix keywords=TODO,HACK cwd=" .. vim.g.project_root_path)
	else
		vim.cmd("TodoQuickFix keywords=TODO,HACK")
	end
end, { desc = "Quickfix for todo-comments" })

-- Draft Paper
vim.keymap.set("n", "<leader>dr", function()
	vim.cmd.pedit(vim.fn.stdpath("cache") .. "/draft.txt")
end, { noremap = true, silent = true })

-- Sh/Lua Temp Script
vim.keymap.set("n", "<leader>sr", function()
	local filetype = vim.bo[vim.api.nvim_get_current_buf()].filetype
	if filetype == "lua" then
		-- vim.cmd.pedit(vim.fn.stdpath("cache") .. "/_temp_script.lua")
		vim.cmd("TempScript lua")
	elseif filetype == "sh" then
		-- vim.cmd.pedit(vim.fn.stdpath("cache") .. "/_temp_script.sh")
		vim.cmd("TempScript sh")
	end
end, { noremap = true, silent = true })

vim.keymap.set("n", "<leader>mr", function()
	vim.cmd.pedit(vim.fn.stdpath("cache") .. "/_todo.md")
end, { noremap = true, silent = true })

-- vim-floaterm
-- vim.keymap.set("t", "<leader><Esc>", "<C-\\><C-n>:q<CR>")
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>")

-- Assembly Explorer
vim.keymap.set("n", "<leader>as", "<cmd>AssemblyExplorer<CR>")

-- Open quickfix for ctags lists
--- @param tags table
function QuickfixCtags(tags)
	-- Tag:
	--    cmd = "",
	--    filename = "",
	--    kind = "u",
	--    name = "games",
	--    static = 0
	--    .....

	local fields_display = {}
	local exclude = {
		["cmd"] = true,
		["static"] = true,
	}

	-- Get all fields displayed in quickfix
	for field, _ in pairs(tags[1]) do
		if not exclude[field] then
			local title = field:sub(1, 1):upper() .. field:sub(2, -1)
			table.insert(fields_display, { field = field, max_length = #title, title = title })
		end
	end

	-- sort fields
	for i, v in ipairs(fields_display) do
		if v.field == "name" then
			table.remove(fields_display, i)
			table.insert(fields_display, 1, v)
		elseif v.field == "filename" then
			table.remove(fields_display, i)
			table.insert(fields_display, v)
		end
	end
	for i, v in ipairs(fields_display) do
		if v.field == "kind" then
			table.remove(fields_display, i)
			table.insert(fields_display, 2, v)
			break
		end
	end

	-- Calculate max length of every fields to be displayed
	for i, tag in ipairs(tags) do
		tag.kind = tag.kind and tag.kind or ""
		tag.cmd = tag.cmd and tag.cmd or ""
		for _, f in ipairs(fields_display) do
			-- Sometimes we get tables in different format.
			-- Here we just drop them if they are different from the first element in vim.fn.taglist.
			-- In the future, we might add mutiple tables in single quickfix.
			-- Currently, it's a good choice to drop them.
			if tag[f.field] ~= nil then
				local length = #tag[f.field]

				-- In string.format("%-ns",xxx), n can not be greater than 99
				if length > 99 then
					length = 99
					tag[f.field] = "..." .. tag[f.field]:sub(-96, -1)
				end
				f.max_length = math.max(f.max_length, length)
			else
				table.remove(tags, i)
				break
			end
		end
	end

	-- Concatenate titles for top row in quickfix
	local top_row = ""
	for _, f in ipairs(fields_display) do
		f.title = f.title == "Name" and "Tag" or f.title
		f.title = f.title == "Filename" and "File" or f.title
		top_row = top_row .. string.format("%-" .. f.max_length .. "s | ", f.title)
	end

	local items = {}
	table.insert(items, {
		module = "ctags",
		text = top_row,
	})

	-- Concatenate every rows in quickfix
	for _, tag in ipairs(tags) do
		local tag_row = ""
		for _, f in ipairs(fields_display) do
			tag_row = tag_row .. string.format("%-" .. f.max_length .. "s | ", tag[f.field])
		end

		table.insert(items, {
			filename = tag.filename,
			module = "ctags",
			-- lnum = 1,
			text = tag_row,
			user_data = {
				cmd = tag.cmd,
				filename = tag.filename,
			},
		})
	end

	vim.fn.setqflist({}, " ", { title = "CTags", items = items })
	vim.cmd("belowright copen")
end

-- WARNING: LSP(lua_ls) will reset vim.opt.tags / vim.o.tags. This will cause tags files not being found.
local function LoadCtags()
	vim.o.tags = ""

	local filetypes = {
		["c_cpp"] = function()
			if vim.g.project_root_path then
				vim.o.tags = vim.o.tags .. vim.g.project_root_path .. "/tagfiles/c/tags,"
			else
				vim.o.tags = vim.o.tags .. "tagfiles/c/tags,"
			end
		end,
		["lua"] = function()
			if vim.g.project_root_path then
				vim.o.tags = vim.o.tags .. vim.g.project_root_path .. "/tagfiles/lua/tags,"
			else
				vim.o.tags = vim.o.tags .. "tagfiles/lua/tags,"
			end
		end,
		["sh"] = function()
			if vim.g.project_root_path then
				vim.o.tags = vim.o.tags .. vim.g.project_root_path .. "/tagfiles/sh/tags,"
			else
				vim.o.tags = vim.o.tags .. "tagfiles/sh/tags,"
			end
		end,
		["make"] = function()
			if vim.g.project_root_path then
				vim.o.tags = vim.o.tags .. vim.g.project_root_path .. "/tagfiles/make/tags,"
			else
				vim.o.tags = vim.o.tags .. "tagfiles/make/tags,"
			end
		end,
		["autotools"] = function()
			local doc_tags = vim.fn.stdpath("config") .. "/docs/**/tags,"
			vim.o.tags = vim.o.tags .. doc_tags
			if vim.g.project_root_path then
				vim.o.tags = vim.o.tags .. vim.g.project_root_path .. "/tagfiles/automake/tags,"
				vim.o.tags = vim.o.tags .. vim.g.project_root_path .. "/tagfiles/autoconf/tags,"
				vim.o.tags = vim.o.tags .. vim.g.project_root_path .. "/tagfiles/m4/tags,"
			else
				vim.o.tags = vim.o.tags .. "tagfiles/automake/tags,"
				vim.o.tags = vim.o.tags .. "tagfiles/autoconf/tags,"
				vim.o.tags = vim.o.tags .. "tagfiles/m4/tags,"
			end
		end,
	}

	local ft = vim.bo[vim.api.nvim_get_current_buf()].filetype
	if ft == "automake" or ft == "autoconf" then
		ft = "autotools"
	elseif ft == "c" or ft == "cpp" then
		ft = "c_cpp"
	end

	-- local ext = vim.fn.expand('%:e')
	if filetypes[ft] then
		filetypes[ft]()
	else
		debug_print("LoadCtags: Unknown filetype " .. ft, 1)
		if vim.g.project_root_path then
			vim.o.tags = vim.o.tags .. vim.g.project_root_path .. "/tagfiles/**/tags,"
		else
			vim.o.tags = vim.o.tags .. "tagfiles/**/tags,"
		end
	end
end

vim.keymap.set("n", "<C-]>", function()
	LoadCtags()
	return "<C-]>"
end, { expr = true })

-- Print Ctags in Quickfix
vim.keymap.set("n", "g]", function()
	LoadCtags()

	-- Precise search
	local tags = vim.fn.taglist("^" .. vim.fn.expand("<cword>") .. "$")

	-- Fuzzy search
	-- local tags = vim.fn.taglist(vim.fn.expand("<cword>"))

	if #tags == 0 then
		debug_print("Tag not found: " .. vim.fn.expand("<cword>"), 4)
	else
		debug_print("Tags: " .. vim.inspect(tags), 1)
		QuickfixCtags(tags)
	end
end, { desc = "Open quickfix for ctags lists in normal mode" })

vim.keymap.set("v", "g]", function()
	LoadCtags()

	vim.cmd('normal! "vy')

	-- Precise search
	local tags = vim.fn.taglist("^" .. vim.fn.getreg("v") .. "$")

	if #tags == 0 then
		debug_print("Tag not found: " .. vim.fn.expand("<cword>"), 4)
	else
		debug_print("Tags: " .. vim.inspect(tags), 1)
		QuickfixCtags(tags)
	end
end, { desc = "Open quickfix for ctags lists in visual mode" })

vim.keymap.set("n", "g}", function()
	-- if vim.g.opened_with_man then
	local word = vim.fn.expand("<cWORD>")
	local name, section = string.match(word, "(.+)%((%d*).*%).*")
	-- vim.notify("name:" .. name .. "\nsection" .. section)
	if section then
		vim.cmd("Man " .. section .. " " .. name)
	else
		vim.cmd("Man " .. name)
	end
	-- else
	-- 	vim.keymap.set("n", "g}", function()
	-- 		vim.cmd([[Sman  ]] .. vim.fn.expand("<cword>") .. [[
	--  /\V]] .. vim.fn.expand("<cword>"))
	-- 	end)
	-- end
end, { desc = "Open man" })

vim.keymap.set("v", "g}", function()
	vim.cmd('normal! "vy')
	vim.cmd([[Man  ]] .. vim.fn.getreg("v") .. [[
  /\V]] .. vim.fn.getreg("v"))
end, { desc = "Open man" })

local function reverse_copy(t)
	local new_t = {}
	for i = #t, 1, -1 do
		table.insert(new_t, t[i])
	end
	return new_t
end

local function slice(tbl, start, end_)
	local res = {}
	start = start or 1
	end_ = end_ or #tbl
	for i = start, end_ do
		if tbl[i] ~= nil then
			res[#res + 1] = tbl[i]
		end
	end
	return res
end

-- Jump to previous of next FILE in jumplist
-- Version: Neovim >= 0.12.0
-- This is an improved version of <C-O> and <C-I>
-- This depends on the improvement of shada, where jumplist separate from '0 in vim.o.shada
-- See more: https://github.com/neovim/neovim/pull/33542
vim.keymap.set("n", "<leader><C-O>", function()
	local jumplists = vim.fn.getjumplist()
	local current_filename = vim.api.nvim_buf_get_name(0)
	local current_position = jumplists[2]
	local jumplist = slice(jumplists[1], 1, current_position)
	local count = 1

	jumplist = reverse_copy(jumplist)
	for _, jumptable in ipairs(jumplist) do
		local filename = vim.api.nvim_buf_get_name(jumptable.bufnr)

		if current_filename ~= filename then
			-- vim.cmd([[keepjumps buffer ]] .. jumptable.bufnr .. [[
			--
			--    call cursor(]] .. jumptable.lnum .. "," .. jumptable.col .. ")")

			local i = 1
			while i <= count do
				vim.api.nvim_feedkeys(vim.keycode("<C-o>"), "n", false)
				i = i + 1
			end

			break
		else
			count = count + 1
		end
	end
end, { desc = "Jump to previous file in jumplist" })

vim.keymap.set("n", "<leader><C-I>", function()
	-- vim.notify("Got it")
	local jumplists = vim.fn.getjumplist()
	local current_filename = vim.api.nvim_buf_get_name(0)
	local current_position = jumplists[2]
	local jumplist = slice(jumplists[1], current_position, #jumplists[1])
	local count = 0
	-- vim.notify(vim.inspect(jumplist))

	for _, jumptable in ipairs(jumplist) do
		local filename = vim.api.nvim_buf_get_name(jumptable.bufnr)
		if current_filename ~= filename then
			local i = 0
			while i <= count do
				vim.api.nvim_feedkeys(vim.keycode("<C-I>"), "n", false)
				i = i + 1
			end

			break
		else
			count = count + 1
		end
	end
end, { desc = "Jump to next file in jumplist" })

-- vim.keymap.set("n", "gO", function()
--   vim.cmd("set splitright | vert lopen | vertical resize 50")
-- end, { noremap = true, silent = true, desc = "Vim-help files navigation" })

-- Open Tmux
vim.keymap.set("n", "<leader>tm", function()
	local scriptpath = vim.fn.stdpath("config") .. "/scripts/loader/tmux.sh"
	exec_bash_scripts(scriptpath)
end, { noremap = true, silent = true })

-- Custom compilation
vim.keymap.set("n", "<leader>mc", function()
	local builder = "custom"
	local current_window_width = vim.api.nvim_win_get_width(0)
	local scriptpath = vim.fn.stdpath("config") .. "/scripts/compile/main.sh"
	local filepath = vim.api.nvim_buf_get_name(0)

	local bin_path
	if vim.g.project_root_path then
		bin_path = vim.g.project_root_path .. "/bin"
	else
		bin_path = vim.api.nvim_buf_get_name(0):match("^(%S+)/.+$") -- This is a absolute path
	end

	-- $@ is current file's absolute path
	-- $bin is project's bin folder
	local command = vim.fn.input("Custom Compilation")
	command = string.gsub(command, "$@", filepath)
	command = string.gsub(command, "$bin", bin_path)

	local stat = vim.uv.fs_stat(scriptpath)
	if stat then -- file exists
		if stat.mode % 128 >= 64 then -- mode is 12 bits int. owner: bits 8-6(rwx). x = 2^6 = 64
			vim.bo.makeprg =
				-- "cd " .. vim.g.project_root_path
				-- .. " && " ..
				scriptpath .. " " .. builder .. ' "' .. command .. '" ' .. current_window_width
		end
	end

	vim.cmd("make | belowright copen 10 | wincmd p")
end, { noremap = true, silent = true, desc = "Customize compilation" })

vim.keymap.set("n", "<leader>te", function()
	vim.cmd("PlenaryBustedFile %:p")
end, { noremap = true, silent = true })

vim.keymap.set("n", "<leader>tr", function()
	vim.cmd("NvimTreeToggle")
end, { noremap = true, silent = true })
