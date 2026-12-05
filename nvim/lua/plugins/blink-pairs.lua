-- https://github.com/saghen/blink.pairs
return {
    'saghen/blink.pairs',
    event = { 'BufReadPost', 'BufNewFile' },
    dependencies = {
        'saghen/blink.lib',
    },
    build = function()
        require('blink.pairs').build():pwait()
    end,
    ---@module 'blink.pairs'
    ---@type blink.pairs.Config
    opts = {},
}
