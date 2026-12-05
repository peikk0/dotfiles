-- https://github.com/akinsho/bufferline.nvim
return {
    'akinsho/bufferline.nvim',
    event = 'VeryLazy',
    dependencies = {
        'catppuccin/nvim',
        'nvim-tree/nvim-web-devicons',
    },
    ---@module 'bufferline'
    ---@type bufferline.UserConfig
    opts = {
        always_show_bufferline = true,
        diagnostics = 'nvim_lsp',
        indicator = {
            icon = '▎',
            style = 'icon',
        },
        mode = 'tabs',
        numbers = 'ordinal',
        offsets = {
            {
                filetype = 'snacks_layout_box',
                text = 'Explorer',
                highlight = 'Directory',
                separator = true,
            },
        },
        -- separator_style = { '', '' },
        separator_style = 'thin',
        show_close_icon = false,
        show_tab_indicator = true,
        themable = true,
    },
    config = function(_, opts)
        require('bufferline').setup({
            highlights = require('catppuccin.special.bufferline').get_theme(),
            options = opts,
        })
    end,
}
