-- https://github.com/TaDaa/vimade
-- Fades inactive windows
return {
    'TaDaa/vimade',
    event = 'VeryLazy',
    opts = {
        -- inactive windows fade fully, another window on the current buffer only partly.
        -- duo ignores `fadelevel`: `window_pct` below 1 weakens it (1 keeps 40% of the colour, 0.67 keeps 60%)
        recipe = { 'duo', { window_pct = 0.67 } },
        -- the inactive winbar is already grey (util/lualine/statusline.lua), don't fade it too
        blocklist = {
            winbar = { highlights = { '/^lualine_/', 'WinBar', 'WinBarNC' } },
        },
    },
}
