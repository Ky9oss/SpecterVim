require("utils.buffer")
require("utils.debug")
require("utils.remote")
require("utils.shell")

-- local project = require("project_nvim.project")
-- local project_root_path = project.get_project_root()

-- Git Push
-- Example: :GitPush this is a commit infomation
vim.api.nvim_create_user_command("GitPush", function(opts)
	if opts.args == nil then
		vim.schedule(function()
			debug_print("GitPush need 1 argument at least.", 4)
		end)
	else
		if vim.g.project_root_path == nil then
			vim.schedule(function()
				debug_print("Can't find the project's root path", 4)
			end)
		else
			if vim.g.is_windows == 1 then
				-- Windows with proxychains
				vim.system({
					"cmd",
					"/c",
					"cd",
					vim.g.project_root_path,
					"&&",
					"git",
					"add",
					".",
					"&&",
					"git",
					"commit",
					"-m",
					opts.args,
					"&&",
					"proxychains",
					"-q",
					"git",
					"push",
					"-u",
					"origin",
					"main",
				}, { text = true }, function(obj)
					if obj.code == 0 then
						vim.schedule(function()
							debug_print(("STDOUT:" .. obj.stdout), 2)
						end)
					else
						vim.schedule(function()
							debug_print(
								"[" .. obj.code .. "] " .. "GitPush Failed! STDERR: " .. obj.stderr,
								vim.log.levels.ERROR
							)
						end)
					end
				end)
			else
				local cwd = vim.split(vim.g.project_root_path, "%s+")[1]
				-- Linux with proxychains
				exec_bash_command("git add .", cwd, function(success)
					if success then
						-- exec_bash_command("git commit -m " .. opts.args:gsub("%s+", "-"), cwd, function(success)
						exec_bash_command('git commit -m "' .. opts.args .. '"', cwd, function(success)
							if success then
								exec_bash_command("proxychains -q git push -u origin main", cwd)
							end
						end)
					end
				end)
			end
		end
	end
end, { desc = "Push codes to 'origin' in main branch.", nargs = 1 })

-- filter useless info in msvc assembly
local function filterMSVC()
	local kept_lines = {}
	local buf = 0

	local positions = {}

	-- Get .rdata
	vim.fn.cursor(1, 1)
	while true do
		local start_pos = vim.fn.searchpos([[CONST]] .. "\t" .. [[SEGMENT]], "cW")
		if start_pos[1] == 0 then
			break
		end

		local end_pos = vim.fn.searchpos([[CONST]] .. "\t" .. [[ENDS]], "cnW")
		if end_pos[1] == 0 then
			break
		end

		table.insert(positions, { start = start_pos, end_ = end_pos })

		vim.fn.cursor(end_pos[1], end_pos[2] + 1)
	end

	-- Get .text
	vim.fn.cursor(1, 1)
	while true do
		local start_pos = vim.fn.searchpos([[_TEXT]] .. "\t" .. [[SEGMENT]], "cW")
		if start_pos[1] == 0 then
			break
		end

		local end_pos = vim.fn.searchpos([[TEXT]] .. "\t" .. [[ENDS]], "cnW")
		if end_pos[1] == 0 then
			break
		end

		local has_ucrt = vim.fn.searchpos([[ucrt]], "cnW", end_pos[1])
		if has_ucrt[1] == 0 or has_ucrt[1] > end_pos[1] then
			table.insert(positions, { start = start_pos, end_ = end_pos })
		end

		vim.fn.cursor(end_pos[1], end_pos[2] + 1)
	end

	if #positions == 0 then
		return
	end

	for _, r in ipairs(positions) do
		local lines = vim.api.nvim_buf_get_lines(buf, r.start[1] - 1, r.end_[1], false)
		for _, line in ipairs(lines) do
			table.insert(kept_lines, line)
		end
	end

	vim.api.nvim_buf_set_lines(buf, 0, -1, true, kept_lines)

	vim.fn.cursor(1, 1)
	vim.cmd.write()
end

-- MSVC EXPLORER
--
-- /Fa             产生 .asm 文件（默认文件名是源文件名+后缀 .asm）
-- /Faoutput.asm   指定输出汇编文件名
--
-- /c              只编译不链接（避免链接器相关符号污染）
--
-- /O1             小代码优化（通常比 /Od 更干净，比 /O2 更可读）
-- /Od             不优化（保留最多源代码痕迹，但会多很多栈操作）
-- /O2             速度优化
--
-- /GS-            关闭 Buffer Security Check
-- /guard:cf-      关闭 Control Flow Guard
--
-- /EHs- /EHc-     关闭 C++ 异常（C++异常会产生非常多展开代码）
-- /GR-            关闭 RTTI（关闭 type_info 等）
--
-- /MT             使用静态多线程运行时（/MD 会引入很多 DLL 导入符号）
--
-- /Oy-            不要省略帧指针（保留 ebp，便于理解栈帧）
-- /Ob0            关闭内联
--
-- /nologo         不要输出版本信息（美观用）
--
--- @param is_remote bool
--- @param compile_options table
function AssemblyExplorerMSVC(is_remote, compile_options)
	local asm_path = vim.g.is_windows == 1 and vim.fn.stdpath("cache") .. "\\_temp_assembly_explorer_msvc.asm"
		or vim.fn.stdpath("cache") .. "/_temp_assembly_explorer_msvc.asm"
	local old_win = vim.api.nvim_get_current_win()
	local asm_bufnr = IsFileVisible("_temp_assembly_explorer_msvc.asm")
	local asm_win

	if asm_bufnr == -1 then
		asm_win = vim.api.nvim_open_win(0, true, {
			split = "right",
			vertical = true,
			width = 55,
		})
		vim.api.nvim_set_current_win(asm_win) -- toggle to asm win
		vim.cmd.edit(vim.fn.fnameescape(asm_path)) -- read file to asm buffer
		vim.api.nvim_set_current_win(old_win) -- toggle back
		asm_bufnr = vim.api.nvim_win_get_buf(asm_win)
	else
		asm_win = NvimBufGetWin(asm_bufnr)
	end

	vim.api.nvim_create_autocmd("FileChangedShellPost", {
		callback = function(args)
			if args.buf == asm_bufnr then
				vim.api.nvim_set_current_win(asm_win) -- toggle to asm win
				filterMSVC()
				vim.api.nvim_set_current_win(old_win) -- toggle back
			end
		end,
		desc = "Asm file have changed",
		-- once = true,
	})

	-- TODO: Add custom_command
	-- TODO: Optimize batch file by env cache on Windows
	if is_remote then
		scp_push(vim.api.nvim_buf_get_name(0), "~/_temp_assembly_explorer_msvc.c", function(flag)
			if flag then
				scp_push(
					vim.fn.stdpath("config") .. "/scripts/asm/AssemblyExplorer.bat",
					"~/AssemblyExplorer.bat",
					function(flag)
						if flag then
							-- both from lua to ssh(powershell) and from powershell to cmd have an escape
							local compile_command = "cmd /c %USERPROFILE%\\\\AssemblyExplorer.bat"
							ssh(compile_command, function(flag)
								if flag then
									scp_pull("~/_temp_assembly_explorer_msvc.asm", asm_path, function(flag)
										if flag then
											vim.notify("[AssemblyExplorer Done]", vim.log.levels.INFO)
										end
									end)
								end
							end)
						end
					end
				)
			end
		end)

		-- add a timer to refresh cause we cannot refresh in vim.system callback function
		local timer = vim.loop.new_timer()
		timer:start(
			0,
			500,
			vim.schedule_wrap(function()
				vim.cmd("silent! checktime")
			end)
		)
		vim.defer_fn(function()
			timer:stop()
		end, 20000) -- 20s
	else
		local custom_command = ""
		for _, o in ipairs(compile_options) do
			custom_command = custom_command .. o .. " "
		end

		vim.cmd(
			'FloatermSend --name=msvc cl /Fa"'
				.. asm_path:gsub([[\]], [[\\]])
				.. '" /c /O1 /GS- /guard:cf- /EHs- /EHc- /GR- /MT /Oy- /Ob0 /nologo /Zc:inline- '
				.. custom_command
				.. vim.api.nvim_buf_get_name(0)
		)
		-- add a timer to refresh cause we cannot refresh in vim.system callback function
		local timer = vim.loop.new_timer()
		timer:start(
			0,
			300, -- 0.3s
			vim.schedule_wrap(function()
				vim.cmd("silent! checktime") -- 20 checks
			end)
		)
		vim.defer_fn(function()
			timer:stop()
		end, 6000) -- 6s
	end
end

-- GCC Remote EXPLORER
--
-- output file path: vim.fn.stdpath("cache") .. "/_temp_assembly_explorer_gcc.s"
--
-- -fno-exceptions  关闭 C++ 异常支持（throw / catch / try 等）
-- -fno-asynchronous-unwind-tables  阻止生成 异步栈展开表（.eh_frame 段中的 DWARF CFI 信息）
-- -fstack-protector  金丝雀
--
--- @param is_remote bool
--- @param compile_options table
function AssemblyExplorerGCC(is_remote, compile_options)
	local asm_bufnr = IsFileVisible("_temp_assembly_explorer_gcc.s")
	local asm_path = vim.fn.stdpath("cache") .. "/_temp_assembly_explorer_gcc.s"
	local old_win = vim.api.nvim_get_current_win()

	local custom_command = "gcc-15 -S -masm=intel -fno-asynchronous-unwind-tables -fno-exceptions "
	for _, o in ipairs(compile_options) do
		custom_command = custom_command .. o .. " "
	end

	if is_remote then
		scp_push(vim.api.nvim_buf_get_name(0), "/tmp/_temp_assembly_explorer_gcc.c", function(flag)
			if flag then
				local compile_command = custom_command
					.. "/tmp/_temp_assembly_explorer_gcc.c -o "
					.. "/tmp/_temp_assembly_explorer_gcc.s"
				ssh(compile_command, function(flag)
					if flag then
						scp_pull(
							"/tmp/_temp_assembly_explorer_gcc.s",
							vim.fn.stdpath("cache") .. "/_temp_assembly_explorer_gcc.s"
						)
					end
				end)
			end
		end)
	else
		local compile_command = custom_command
			.. vim.api.nvim_buf_get_name(0)
			.. " -o "
			.. vim.fn.stdpath("cache")
			.. "/_temp_assembly_explorer_gcc.s"
		vim.system(vim.split(compile_command, "%s+"), { text = true }, function(obj)
			if obj.code ~= 0 then
				vim.notify("[AssemblyExplorer Failed]" .. (obj.stderr or "?"), vim.log.levels.ERROR)
			end
		end)
	end

	if asm_bufnr == -1 then
		local asm_win = vim.api.nvim_open_win(0, true, {
			split = "right",
			vertical = true,
			width = 55,
		})
		vim.api.nvim_set_current_win(asm_win) -- toggle to asm win
		vim.cmd.edit(vim.fn.fnameescape(asm_path)) -- read file to asm buffer
		vim.api.nvim_set_current_win(old_win) -- toggle back
	end

	local timer = vim.loop.new_timer()
	timer:start(
		0,
		300, -- 0.3s
		vim.schedule_wrap(function()
			vim.cmd("silent! checktime") -- 20 checks
		end)
	)
	vim.defer_fn(function()
		timer:stop()
	end, 6000) -- 6s
end

-- Example: AssemblyExplorer gcc -O3
vim.api.nvim_create_user_command("AssemblyExplorer", function(opts)
	if opts.args == nil then
		vim.notify("AssemblyExplorer need 1 argument at least.", vim.log.levels.ERROR)
	else
		local compiler = opts.fargs[1]

		table.remove(opts.fargs, 1)
		local compile_options = opts.fargs or {}

		local filetype = vim.bo[vim.api.nvim_get_current_buf()].filetype
		if filetype == "c" or filetype == "cpp" then
			if string.lower(compiler) == "msvc" then
				local is_remote = vim.g.is_windows ~= 1
				AssemblyExplorerMSVC(is_remote, compile_options)
			elseif string.lower(compiler) == "gcc" then
				local is_remote = vim.g.is_windows == 1
				AssemblyExplorerGCC(is_remote, compile_options)
			end
		end
	end
end, { desc = "Get assembly for current buffer.", nargs = "+" })

-- Generate Ctags
-- Usage: GenCtags c make
vim.api.nvim_create_user_command("GenCtags", function(opts)
	local scriptpath = vim.fn.stdpath("config") .. "/scripts/ctags/generator.sh"
	local params = opts.fargs or { "c" }
	if vim.g.project_root_path then
		exec_bash_scripts(scriptpath, params, vim.g.project_root_path)
	else
		exec_bash_scripts(scriptpath, params, ".")
	end
end, { desc = "Generate Ctags", nargs = "+" })

-- Dump GCC predefined macros
vim.api.nvim_create_user_command("DumpPredefinedMacro", function(opts)
	local cmd = "gcc -dM -E -x c /dev/null | grep " .. vim.fn.expand("<cword>")
	exec_bash_command(cmd)
end, { desc = "Dump GCC predefined macros → Quickfix" })

-- Syscall table
vim.api.nvim_create_user_command("SyscallTable", function(opts)
	local syscall_table = vim.fn.stdpath("config") .. "/docs/syscall_64.tbl"
	vim.bo.makeprg = "cat " .. syscall_table
	vim.cmd("make | belowright copen 10 | wincmd p")
end, { desc = "Dump GCC predefined macros → Quickfix" })

-- Search current word
vim.api.nvim_create_user_command("SearchCurrentWord", function(opts)
	local cursor = vim.api.nvim_win_get_cursor(0)
	local current_word = vim.fn.expand("<cword>")
	vim.api.nvim_win_set_cursor(0, { 1, 1 })
	vim.cmd("/\\V" .. current_word)
	vim.api.nvim_win_set_cursor(0, { cursor[1], cursor[2] })
end, { desc = "Search current word" })

-- Temp Script
vim.api.nvim_create_user_command("TempScript", function(opts)
	if opts.args == nil then
		vim.notify("TempScript need 1 argument.", vim.log.levels.ERROR)
	else
		vim.cmd.pedit(vim.fn.stdpath("cache") .. "/_temp_script." .. opts.args)
	end
end, { desc = "A command to create multiple types temporary files", nargs = 1 })

-- Fuzzy search for custom help files
--
-- Example:
--  :Help
--  :Help AC_DEFINE
vim.api.nvim_create_user_command("Help", function(opts)
	local ok, builtin = pcall(require, "telescope.builtin")
	if ok then
		if opts.args == nil then
			builtin.live_grep({
				prompt_title = "Help",
				cwd = vim.fn.stdpath("config") .. "/doc",
				type_filter = "txt",
			})
		else
			builtin.live_grep({
				prompt_title = "Help",
				cwd = vim.fn.stdpath("config") .. "/doc",
				type_filter = "txt",
				default_text = opts.args,
			})
		end
	end
end, { desc = "Fuzzy search for custom help files", nargs = "?" })

--Telescope jumplist
vim.api.nvim_create_user_command("Ju", function()
	require("telescope.builtin").jumplist()
end, { desc = "Telescope jumplist" })

--LspInfo
vim.api.nvim_create_user_command("LspInfo", function()
	vim.cmd("checkhealth vim.lsp")
end, { desc = "Telescope jumplist" })

--TSInstallAll
vim.api.nvim_create_user_command("TSInstallAll", function()
	require("nvim-treesitter").install({
		"awk",
		"bash",
		"c",
		"c_sharp",
		"cmake",
		"cpp",
		"editorconfig",
		"git_config",
		"git_rebase",
		"gitattributes",
		"gitcommit",
		"gitignore",
		"go",
		"html",
		"java",
		"javadoc",
		"javascript",
		"jq",
		"json",
		"kotlin",
		"latex",
		"llvm",
		"lua",
		"luadoc",
		"make",
		"markdown",
		"markdown_inline",
		"nasm",
		"nginx",
		"nim",
		"perl",
		"php",
		"powershell",
		"python",
		"requirements",
		"ruby",
		"rust",
		"sql",
		"svelte",
		"strace",
		"swift",
		"toml",
		"typescript",
		"tsx",
		"vim",
		"vimdoc",
		"vue",
		"xml",
		"yaml",
	})
end, { desc = "Install all treesitters I need" })
