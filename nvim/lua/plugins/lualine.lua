-- https://github.com/nvim-lualine/lualine.nvim
-- What the bars show is in util/lualine/statusline.lua and util/lualine/winbar.lua, the tabs in util/lualine/tabline.lua

-- Splits with their own winbar, or nothing to describe (floats never get one)
local no_winbar = {
    'snacks_dashboard',
    'snacks_layout_box',
    'snacks_terminal',
    'oil',
    'dap-view',
    'dap-view-term',
    'dap-repl',
    'neotest-summary',
    'neotest-output-panel',
    'trouble',
    'qf',
    'opencode',
    'opencode_output',
    'opencode_diff_list',
    'opencode_diff_messages',
    'NeogitStatus',
    'DiffviewFiles',
    'DiffviewFileHistory',
}

return {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-tree/nvim-web-devicons', 'SmiteshP/nvim-navic' },
    opts = function()
        local c = require('catppuccin.palettes').get_palette()
        local statusline = require('util.lualine.statusline')
        local winbar = require('util.lualine.winbar')

        return {
            options = {
                theme = statusline.theme(c),
                component_separators = { left = '', right = '' },
                section_separators = { left = '', right = '' },
                globalstatus = true,
                disabled_filetypes = { winbar = no_winbar },
            },
            sections = statusline.sections(c),
            winbar = winbar.sections(c, true),
            inactive_winbar = winbar.sections(c, false),
            tabline = {
                lualine_c = {
                    {
                        function()
                            return require('util.lualine.tabline').render()
                        end,
                        padding = 0,
                    },
                },
            },
        }
    end,
}
