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

--- Open the syntax tree of the current buffer, or close it. :InspectTree would reopen it
local function toggle_tree()
    if vim.b.dev_base then -- clicked in the tree window itself
        vim.cmd.close()
        return
    end
    local win = vim.b.dev_inspect -- set by :InspectTree, and left behind when the tree is closed
    if win and vim.api.nvim_win_is_valid(win) and vim.b[vim.api.nvim_win_get_buf(win)].dev_base then
        vim.api.nvim_win_close(win, false)
    else
        vim.cmd.InspectTree()
    end
end

local ts_cache = { time = 0 } ---@type { time: integer, buf?: integer, state?: util.treesitter.Status, lang?: string }

--- Treesitter status of the current buffer, looked up once for all the calls of a redraw
---@return util.treesitter.Status?
---@return string? lang
local function treesitter_status()
    local buf = vim.api.nvim_get_current_buf()
    local now = vim.uv.now() -- the same for a whole redraw
    if ts_cache.time ~= now or ts_cache.buf ~= buf then
        local state, lang = require('util.treesitter').status(buf)
        ts_cache = { time = now, buf = buf, state = state, lang = lang }
    end
    return ts_cache.state, ts_cache.lang
end

--- Whether treesitter is in use: click to toggle the syntax tree, or to install the missing parser
---@param c table catppuccin palette
---@param active boolean
local function treesitter(c, active)
    local colours = { active = c.teal, off = c.overlay1, missing = c.peach }
    return {
        function()
            return treesitter_status() == 'missing' and symbols.treesitter .. ' +' or symbols.treesitter
        end,
        cond = function()
            return treesitter_status() ~= nil
        end,
        color = active and function()
            return { fg = colours[treesitter_status()] }
        end or nil,
        on_click = function()
            focus_clicked_window()
            local state, lang = treesitter_status()
            if state == 'missing' and lang then
                require('util.treesitter').install(vim.api.nvim_get_current_buf(), lang, vim.api.nvim_get_current_win())
            elseif state then
                toggle_tree()
            end
        end,
    }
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
        treesitter(c, active),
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
