-- https://github.com/folke/lazydev.nvim

return {
    'folke/lazydev.nvim',
    dependencies = { 'DrKJeff16/wezterm-types' },
    ft = 'lua',
    ---@module 'lazydev'
    ---@type lazydev.Config
    opts = {
        library = {
            { path = 'wezterm-types', mods = { 'wezterm' } },
            { path = 'snacks.nvim', words = { 'Snacks' } },
            { path = 'blink.lib', words = { 'pwait' } },
        },
    },
}
