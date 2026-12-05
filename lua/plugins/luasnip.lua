return {
  "L3MON4D3/LuaSnip",
  version = "v2.*",
  lazy = false,
  config = function()
    require("luasnip.loaders.from_snipmate").lazy_load({ paths = { vim.fn.stdpath("config") .. "/snippets" } })
  end,
}
