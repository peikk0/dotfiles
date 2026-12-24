-- https://github.com/TaDaa/vimade
-- Fades inactive windows
return {
    'TaDaa/vimade',
    event = 'VeryLazy',
    opts = {
        -- inactive windows fade fully, another window on the current buffer only partly.
        recipe = { 'duo' },
        -- the inactive winbar is already grey (util/lualine/statusline.lua), don't fade it too
        blocklist = {
            winbar = { highlights = { '/^lualine_/', 'WinBar', 'WinBarNC' } },
        },
    },
}
