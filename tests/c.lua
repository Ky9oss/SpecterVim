local path = vim.fn.stdpath("config") .. "/ftplugin/c.lua"
local chunk, err = loadfile(path)
if not chunk then
    error(err)
end
chunk()
vim.inspect(get_include_search_path(get_headers))
