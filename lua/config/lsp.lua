require("utils.debug")

-- NOTE: [ctags-lsp + nvim-cmp-lsp] could show ctags for completion. But too many omissions and redundancy!
-- TODO: act just like LSP. No redundancy !
-- local tagfile_path
-- if vim.g.project_root_path then
-- 	tagfile_path = vim.g.project_root_path .. "/tagfiles/c/tags"
-- else
-- 	tagfile_path = "tagfiles/c/tags"
-- end
-- if vim.uv.fs_stat(tagfile_path) then -- exist
--   local capabilities = require('cmp_nvim_lsp').default_capabilities()
-- 	vim.lsp.config("ctags_lsp", {
--      capabilities = capabilities,
-- 		cmd = { "ctags-lsp", "--tagfile=" .. tagfile_path },
-- 		filetypes = { "c", "cpp" },
-- 	})
-- 	vim.lsp.enable("ctags_lsp")
-- 	debug_print("Load tag files in ctags_lsp: " .. tagfile_path, 1)
-- else
-- 	debug_print("Tag files not found: " .. tagfile_path, 1)
-- end

if vim.g.use_lsp == 1 then
	vim.lsp.config("*", {
		capabilities = {
			textDocument = {
				semanticTokens = {
					multilineTokenSupport = true,
				},
			},
		},
		root_markers = { ".git", ".editorconfig", ".gitignore" },
	})

	if vim.g.clangd == 1 then
		vim.lsp.config("clangd", {
			filetypes = { "c", "cpp" },
		})
		-- vim.lsp.enable("clangd")
	end

	vim.lsp.config("pylsp", {
		-- on_new_config = function(new_config, root_dir) -- use python with pyenv
		--   if not vim.g.is_windows == 1 then
		--     local python_path = vim.fn.systemlist("pyenv which python")[1]
		--     if vim.fn.filereadable(python_path) == 1 then
		--       new_config.settings.pylsp.configurationSources = { "pycodestyle" }
		--       new_config.settings.pylsp.plugins.jedi = { environment = python_path }
		--     end
		--   end
		-- end,
		settings = {
			pylsp = {
				plugins = {
					pycodestyle = { enabled = false },
					mccabe = { enabled = false },
					mypy = { enabled = true },
				},
			},
		},
	})
	vim.lsp.enable("pylsp")

	vim.lsp.config("rust_analyzer", {
		settings = {
			["rust-analyzer"] = {
				diagnostics = {
					enable = false,
				},
				cargo = {
					allFeatures = true,
				},
				procMacro = {
					enable = true,
				},
			},
		},
	})
	vim.lsp.enable("rust_analyzer")

	vim.lsp.enable("asm_lsp")

	vim.lsp.config("lua_ls", {
		on_init = function(client)
			if client.workspace_folders then
				local path = client.workspace_folders[1].name
				if
					path ~= vim.fn.stdpath("config")
					and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
				then
					return
				end
			end

			client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
				diagnostics = {
					globals = { "vim" },
				},
				runtime = {
					version = "LuaJIT",

					-- Tell the language server how to find Lua modules same way as Neovim
					-- (see `:h lua-module-load`)
					path = {
						"?.lua",
						"lua/?.lua",
						"lua/?/init.lua",
					},
				},
				-- Make the server aware of Neovim runtime files
				workspace = {
					checkThirdParty = false,
					library = {
						vim.env.VIMRUNTIME,
						"${3rd}/luv/library",
						"${3rd}/busted/library",
						-- Depending on the usage, you might want to add additional paths
						-- here.
						-- '${3rd}/busted/library'
					},
					-- Or pull in all of 'runtimepath'.
					-- NOTE: this is a lot slower and will cause issues when working on
					-- your own configuration.
					-- See https://github.com/neovim/nvim-lspconfig/issues/3189
					-- library = {
					--   vim.api.nvim_get_runtime_file('', true),
					-- }
				},
			})
		end,
		settings = {
			Lua = {},
		},
	})

	vim.lsp.enable("lua_ls")
end
