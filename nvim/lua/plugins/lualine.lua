-- https://github.com/nvim-lualine/lualine.nvim
local diff_symbols = { added = ' ', modified = ' ', removed = ' ' }
local fileformat_symbols = { unix = '', dos = '', mac = '' }
local diagnostic_symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' }
local branch_icon = ' '
local neovim_icon = ''

-- Flat theme: no section backgrounds. Mode and location take the mode colour,
-- branch and progress keep the same colour in every mode
local function flat_theme(c)
    local function mode(colour)
        return {
            a = { fg = colour, bg = c.mantle, gui = 'bold' },
            b = { fg = c.sapphire, bg = c.mantle },
            c = { fg = c.text, bg = c.mantle },
        }
    end
    local grey = { fg = c.overlay1, bg = c.mantle, gui = '' }
    return {
        normal = mode(c.blue),
        insert = mode(c.green),
        visual = mode(c.mauve),
        replace = mode(c.red),
        command = mode(c.peach),
        terminal = mode(c.green),
        inactive = { a = grey, b = grey, c = grey },
    }
end

-- Statusline of active and inactive windows. Inactive ones set no colours, so the
-- grey of the theme applies, and show the Neovim logo in place of the mode
local function statusline(c, active)
    local function colour(fg)
        return active and { fg = fg } or nil
    end
    local teal = colour(c.teal)
    local logo = function()
        return neovim_icon
    end

    return {
        lualine_a = { active and { 'mode', icon = neovim_icon } or logo },
        lualine_b = {
            { 'branch', icon = branch_icon },
            { 'diff', symbols = diff_symbols, colored = active },
            { 'diagnostics', symbols = diagnostic_symbols, colored = active },
        },
        lualine_c = {
            { 'filename', path = 1, color = colour(c.sky) },
        },
        lualine_x = {
            { 'encoding', show_bomb = true, color = teal },
            { 'fileformat', symbols = fileformat_symbols, color = teal },
            { 'filetype', colored = active, color = colour(c.sky) },
        },
        lualine_y = { 'progress' },
        lualine_z = { 'location' },
    }
end

return {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = function()
        local c = require('catppuccin.palettes').get_palette()
        local peach = { fg = c.peach }

        return {
            options = {
                icons_enabled = true,
                theme = flat_theme(c),
                component_separators = { left = '', right = '' },
                section_separators = { left = '', right = '' },
            },
            sections = statusline(c, true),
            inactive_sections = statusline(c, false),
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
                        color = peach,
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
                        color = peach,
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
                        color = { fg = c.sapphire },
                        symbols = {
                            done = '',
                            spinner = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' },
                        },
                    },
                },
            },
        }
    end,
}
