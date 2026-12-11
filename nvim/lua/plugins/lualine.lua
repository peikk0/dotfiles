-- https://github.com/nvim-lualine/lualine.nvim
local diff_symbols = { added = ' ', modified = ' ', removed = ' ' }
local fileformat_symbols = { unix = '', dos = '', mac = '' }
local diagnostic_symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' }

return {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
        options = {
            icons_enabled = true,
            theme = 'catppuccin-nvim',
            component_separators = { left = '', right = '' },
            section_separators = { left = '', right = '' },
        },
        sections = {
            lualine_a = { 'mode' },
            lualine_b = {
                { 'branch', icon = ' ' },
                { 'diff', symbols = diff_symbols },
                { 'diagnostics', symbols = diagnostic_symbols },
            },
            lualine_c = {
                { 'filename', path = 1 },
            },
            lualine_x = {
                { 'encoding', show_bomb = true },
                { 'fileformat', symbols = fileformat_symbols },
                { 'filetype' },
            },
            lualine_y = { 'progress' },
            lualine_z = { 'location' },
        },
        inactive_sections = {
            -- the Neovim logo where the mode is in the active window
            lualine_a = {
                {
                    function()
                        return ''
                    end,
                },
            },
            lualine_b = {
                { 'branch', icon = ' ' },
                { 'diff', symbols = diff_symbols, colored = false },
                { 'diagnostics', symbols = diagnostic_symbols, colored = false },
            },
            lualine_c = {
                { 'filename', path = 1 },
            },
            lualine_x = {
                { 'encoding', show_bomb = true },
                { 'fileformat', symbols = fileformat_symbols },
                { 'filetype', colored = false },
            },
            lualine_y = { 'progress' },
            lualine_z = { 'location' },
        },
        tabline = {
            lualine_c = {
                {
                    function()
                        return require('util.tabline').render()
                    end,
                    padding = 0,
                },
            },
            -- pending updates, hidden when there are none
            lualine_x = {
                {
                    function()
                        return require('util.updates').lazy()
                    end,
                    icon = '󰒲',
                    cond = function()
                        return require('util.updates').lazy() > 0
                    end,
                    on_click = function()
                        vim.cmd.Lazy()
                    end,
                },
                {
                    function()
                        return require('util.updates').mason()
                    end,
                    icon = '',
                    cond = function()
                        return require('util.updates').mason() > 0
                    end,
                    on_click = function()
                        vim.cmd.Mason()
                    end,
                },
            },
            -- language servers of the current buffer
            lualine_y = {
                {
                    'lsp_status',
                    icon = '',
                    symbols = {
                        done = '',
                        spinner = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' },
                    },
                },
            },
        },
    },
}
