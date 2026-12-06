--- Print debug informations
--- @param message string log message
--- @param level number log level
--- @return nil
function debug_print(message, level)
	if vim.g.debug == false and level <= 1 then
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
	vim.notify(string.format("^_^ %s:%d\n%s\n", info.source, info.currentline, formatted_message), level)
end
