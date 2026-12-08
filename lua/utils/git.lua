M = {}

function M.git_auto_update()
	if vim.g.project_root_path == nil then
		vim.schedule(function()
			debug_print("Can't find the project's root path", 4)
		end)
	else
		if vim.g.is_windows == 1 then
			vim.system({
				"proxychains",
				"-q",
				"git",
				"fetch",
				"https://github.com/Ky9oss/SpecterVim",
			}, { text = true, cwd = vim.g.project_root_path }, function(obj)
				if obj.code == 0 and obj.stderr == nil then
					vim.system({
						"git",
						"status",
					}, { text = true, cwd = vim.g.project_root_path }, function(obj)
						if obj.code == 0 and obj.stderr == nil then
							if
								nil ~= obj.stdout
								and nil == string.find(obj.stdout, "Your branch is up to date with", 1, true)
							then
								vim.schedule(function()
									debug_print("Git repo has new commits. Ready to pull.\n" .. obj.stdout, 1)
								end)
								vim.system({
									"proxychains",
									"-q",
									"git",
									"pull",
								}, { text = true, cwd = vim.g.project_root_path }, function(obj)
									if obj.code == 0 then
										vim.schedule(function()
											debug_print(
												"Git auto update has done. Recommend restarting neovim.\n" .. obj.stdout,
												vim.log.levels.INFO
											)
										end)
									else
										vim.schedule(function()
											debug_print(
												"\nGit pull error(code:" .. obj.code .. ")" .. obj.stderr,
												vim.log.levels.ERROR
											)
										end)
									end
								end)
							else
								vim.schedule(function()
									debug_print("Git: Your branch is up to date.", 1)
								end)
							end
						else
							vim.schedule(function()
								debug_print(
									"[" .. obj.code .. "] " .. "Failed! STDERR: " .. obj.stderr,
									vim.log.levels.ERROR
								)
							end)
						end
					end)
				else
					vim.schedule(function()
						debug_print("[" .. obj.code .. "] " .. "Failed! STDERR: " .. obj.stderr, vim.log.levels.ERROR)
					end)
				end
			end)
		else
			local cwd = vim.g.project_root_path

			vim.system(
				{ "proxychains", "-q", "git", "fetch", "https://github.com/Ky9oss/SpecterVim" },
				{ text = true, cwd = cwd },
				function(obj)
					if obj.code == 0 then
						vim.system({ "git", "status" }, { text = true, cwd = cwd }, function(obj)
							if obj.code == 0 then
								if
									obj.stdout ~= nil
									and obj.stdout:find("Your branch is up to date with", 1, true) == nil
								then
									vim.schedule(function()
										debug_print("Git repo has new commits. Ready to pull.", 1)
									end)
									vim.system(
										{ "proxychains", "-q", "git", "pull" },
										{ text = true, cwd = cwd },
										function(obj)
											if obj.code == 0 then
												vim.schedule(function()
													debug_print(
														"Git auto update has done. Recommend restarting neovim.\n"
															.. obj.stdout,
														vim.log.levels.INFO
													)
												end)
											else
												vim.schedule(function()
													debug_print(
														"\nGit pull error(code:" .. obj.code .. ")" .. obj.stderr,
														vim.log.levels.ERROR
													)
												end)
											end
										end
									)
								else
									vim.schedule(function()
										debug_print("Git: Your branch is up to date.", 1)
									end)
								end
							else
								vim.schedule(function()
									debug_print(
										"\nGit status error(code:" .. obj.code .. ")" .. obj.stderr,
										vim.log.levels.ERROR
									)
								end)
							end
						end)
					else
						vim.schedule(function()
							debug_print(
								"\nGit fetch error(code:" .. obj.code .. ")" .. obj.stderr,
								vim.log.levels.ERROR
							)
						end)
					end
				end
			)
		end
	end
end

function is_git_repo() end

-- Used to auto add Session.vim in .gitignore
function live_grep(filepath, pattern) end

-- local function file_contains_rg_async(path, pattern, callback)
--   path = vim.fn.expand(path)
--   vim.system(
--     { 'rg', '-q', '--fixed-strings', pattern, path },
--     { text = true },
--     function(obj)
--       callback(obj.code == 0)
--     end
--   )
-- end
--
-- file_contains_rg_async('path/to/file', 'target text', function(found)
--   if found then
--     print('found')
--   end
-- end)

return M
