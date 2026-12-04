-- https://github.com/Wansmer/treesj
return {
    'Wansmer/treesj',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    opts = {
        use_default_keymaps = false,
    },
    keys = {
        {
            '<Leader>m',
            function()
                require('treesj').toggle()
            end,
            desc = 'Toggle split/join lines',
        },
    },
}
