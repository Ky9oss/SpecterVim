return {
    'saecki/crates.nvim', -- rust crates.io
    lazy = true,
    ft = "rust",
    config = function()
        require('crates').setup()
    end,
}
