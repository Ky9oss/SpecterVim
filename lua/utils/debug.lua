--- Print debug informations
--- @param message string log message
--- @param level number log level
--- @return nil
function debug_print(message, level)
	if vim.g.debug == false then
		return
	end

	--[[ vim.log.levels = {
    DEBUG = 1,
    ERROR = 4,
    INFO = 2,
    OFF = 5,
    TRACE = 0,
    WARN = 3,
  } ]]
	local formatted_message = ""
	for line in message:gmatch("[^\r\n]+") do
		formatted_message = formatted_message .. "\t" .. line .. "\n"
	end
	info = debug.getinfo(2, "Sl")
	vim.schedule(function()
		vim.notify(string.format("^_^ %s:%d\n%s\n", info.source, info.currentline, formatted_message), level)
	end)
end

-- vim.api.nvim_create_augroup("DEBUG", { clear = true })
-- vim.api.nvim_create_user_command("SpecterDebug", function(opts)
-- 	vim.api.nvim_create_autocmd({ "CursorHold" }, {
-- 		group = "DEBUG",
-- 		callback = function(args)
-- 			print("DEBUG: Buf Event:", args.event, args.buf)
-- 		end,
-- 	})
-- end, { desc = "Get events", nargs = "?" })

-- Hook paste for Shada
-- vim.paste = (function(overridden)
-- 	return function(lines, phase)
-- 		print("SpecterVim: hook paste")
-- 		vim.cmd("rshada")
-- 		return overridden(lines, phase)
-- 	end
-- end)(vim.paste)
