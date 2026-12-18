-- Content of the winbar (lualine sections), see plugins/lualine.lua
local symbols = require('util.lualine.symbols')

local M = {}

--- A winbar can be clicked on any window: act on that one, not on the focused window
local function focus_clicked_window()
    local win = vim.fn.getmousepos().winid
    if win ~= 0 then
        vim.api.nvim_set_current_win(win)
    end
end

--- Open Diffview on the file of the clicked winbar
local function open_file_diff()
    focus_clicked_window()
    vim.cmd.DiffviewOpen('--selected-file=' .. vim.fn.fnameescape(vim.api.nvim_buf_get_name(0)))
end

local function pick_filetype()
    focus_clicked_window()
    require('util.filetype').pick()
end

-- The winbar describes a window and its file. Its colours are a gradient: blue to sapphire on
-- the left, teal back to blue on the right. Inactive windows set no colours,
-- so the grey of the theme applies
---@param c table catppuccin palette
---@param active boolean whether it is the winbar of the focused window
function M.sections(c, active)
    local function colour(fg)
        return active and { fg = fg } or nil
    end
    local teal = colour(c.teal)

    local breadcrumbs = {
        'navic',
        navic_opts = { highlight = active, separator = ' › ' }, -- icons coloured by kind
        color = colour(c.overlay2), -- the leading separator, navic colours the rest
        padding = { left = 0, right = 1 }, -- the file name already ends with a space
        fmt = function(location)
            return location ~= '' and '› ' .. location or ''
        end,
        cond = function() -- dropped first in narrow windows
            return vim.api.nvim_win_get_width(0) >= 100 and require('nvim-navic').is_available()
        end,
    }

    local right = {
        { 'diagnostics', symbols = symbols.diagnostics, colored = active },
        { 'diff', symbols = symbols.diff, colored = active, on_click = open_file_diff },
        { 'encoding', show_bomb = true, color = teal },
        { 'fileformat', symbols = symbols.fileformat, color = teal },
        { 'filetype', colored = active, color = colour(c.sky), on_click = pick_filetype },
    }

    return {
        lualine_c = {
            {
                'filetype',
                icon_only = true,
                colored = active,
                on_click = pick_filetype,
                separator = '',
                padding = { left = 1, right = 0 },
            },
            {
                'filename',
                path = 1,
                symbols = { modified = symbols.modified },
                color = colour(c.blue),
                padding = { left = 0, right = 1 }, -- the icon already ends with a space
            },
            breadcrumbs,
        },
        lualine_x = right,
        lualine_y = { 'progress' },
        -- lualine_z takes the mode's colour, bold: keep it blue and regular, the end of the gradient
        lualine_z = {
            {
                function()
                    return symbols.line .. '%-3l ' .. symbols.column .. '%-2v'
                end,
                color = active and { fg = c.blue, gui = '' } or nil,
            },
        },
    }
end

return M
