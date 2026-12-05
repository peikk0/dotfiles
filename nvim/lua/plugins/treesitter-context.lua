-- https://github.com/nvim-treesitter/nvim-treesitter-context
return {
    'nvim-treesitter/nvim-treesitter-context',
    lazy = true, -- loaded by the <Leader>ut toggle
    ---@module 'treesitter-context'
    ---@type TSContext.UserConfig
    opts = {
        enable = false, -- toggle with <Leader>ut
    },
}
