require("utils.debug")

local M = {}
M.headers = {}
M.source_name = "custom_c"

local function custom_c_source(headers)
	local source = {}

	---Return whether this source is available in the current context or not (optional).
	---@return boolean
	function source:is_available()
		return vim.bo.filetype == "c"
	end

	---Return the debug name of this source (optional).
	---@return string
	function source:get_debug_name()
		return "custom c source"
	end

	---Return LSP's PositionEncodingKind.
	---@NOTE: If this method is omitted, the default value will be `utf-16`.
	---@return lsp.PositionEncodingKind
	function source:get_position_encoding_kind()
		return "utf-8"
	end

	---WARN：该函数用于判断：光标前面哪一段文字，算是‘正在补全的词’。
	---比如`#include <std|`中的`std`（`|`代表光标，[[\k\+]]）
	---If this is omitted, nvim-cmp will use a default keyword pattern. See |cmp-config.completion.keyword_pattern|.
	---@return string
	function source:get_keyword_pattern()
		return [[\k\+]]
	end

	---Return trigger characters for triggering completion (optional).
	function source:get_trigger_characters()
		return { "<" }
	end

	---Invoke completion (required).
	---@param params cmp.SourceCompletionApiParams
	---@param callback fun(response: lsp.CompletionResponse|nil)
	function source:complete(params, callback)
		local line = params.context.cursor_before_line
		if line:match("#include%s*<[^>]*$") then
			local items = {}
			for _, v in ipairs(M.headers) do
				local item = { label = v, kind = require("cmp").lsp.CompletionItemKind.Module }
				table.insert(items, #items + 1, item)
			end
			callback(items)
		end
	end

	---Resolve completion item (optional). This is called right before the completion is about to be displayed.
	---Useful for setting the text shown in the documentation window (`completion_item.documentation`).
	---@param completion_item lsp.CompletionItem
	---@param callback fun(completion_item: lsp.CompletionItem|nil)
	function source:resolve(completion_item, callback)
		callback(completion_item)
	end

	---Executed after the item was selected.
	---@param completion_item lsp.CompletionItem
	---@param callback fun(completion_item: lsp.CompletionItem|nil)
	function source:execute(completion_item, callback)
		callback(completion_item)
	end

	---Register source to nvim-cmp.
	require("cmp").register_source(M.source_name, source)
end

---@param isp table include search path
---@return table headers header files base names
local function get_headers(isp)
	local headers = {}
	for _, v in ipairs(isp) do
		for name, type in vim.fs.dir(v, { depth = 2 }) do
			if type == "file" then
				table.insert(headers, #headers + 1, vim.fs.basename(name))
			end
		end
	end
	vim.list.unique(headers)
	return headers
end

function M.register_c_headers()
	local isp = {}
	if vim.g.is_windows == 1 then
		-- TODO: windows
		return isp
	end

	-- get include search path
	vim.system({ "gcc", "-E", "-Wp,-v", "-xc", "/dev/null" }, { text = true }, function(obj)
		local found = false
		for line in obj.stderr:gmatch("[^\r\n]+") do
			if found == true then
				if nil ~= line:find("End of search list%.") then
					M.headers = get_headers(isp)
					vim.schedule(function()
						debug_print("cmp: Get c header files", 1)
					end)
				else
					table.insert(isp, #isp + 1, vim.trim(line))
				end
			end
			if found == false and nil ~= line:find("#include <%.%.%.> search starts here:") then
				found = true
			end
		end
	end)

	custom_c_source(M.headers)
end
return M
