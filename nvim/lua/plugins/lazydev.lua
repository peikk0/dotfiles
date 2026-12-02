-- https://github.com/folke/lazydev.nvim

return {
    'folke/lazydev.nvim',
    dependencies = { 'DrKJeff16/wezterm-types' },
    ft = 'lua',
    opts = {
        library = {
            { path = 'wezterm-types', mods = { 'wezterm' } },
        },
    },
}
