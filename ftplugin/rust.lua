local npairs = require("nvim-autopairs")
local Rule = require("nvim-autopairs.rule")
local cond = require("nvim-autopairs.conds")

npairs.add_rule(Rule("<", ">", {
		-- avoid conflict with nvim-ts-autotag
		"-html",
		"-javascriptreact",
		"-typescriptreact",
	})
	:with_pair(
		-- rust ::<T>
		cond.before_regex("%a+:?:?", 3)
	)
	:with_move(function(opts)
		return opts.char == ">"
	end))
