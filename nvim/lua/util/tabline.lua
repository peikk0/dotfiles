-- Tab pages as two-tone pills, like the WezTerm and tmux tabs (a lualine tabline component)
local M = {}

local MAX_TITLE = 30
local CAP_LEFT, CAP_RIGHT = '', ''

local severities = {
    { vim.diagnostic.severity.ERROR, '', 'red' },
    { vim.diagnostic.severity.WARN, '', 'yellow' },
    { vim.diagnostic.severity.INFO, '', 'sky' },
    { vim.diagnostic.severity.HINT, '', 'teal' },
}

-- the tabline is redrawn often: only define a highlight group when it changes
local defined = {} ---@type table<string, vim.api.keyset.highlight>
local palette ---@type table<string, string>?

vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('tabline_colours', { clear = true }),
    callback = function()
        defined, palette = {}, nil
    end,
})

---@param name string
---@param spec vim.api.keyset.highlight
---@return string statusline item switching to the highlight group
local function hl(name, spec)
    if not vim.deep_equal(defined[name], spec) then
        vim.api.nvim_set_hl(0, name, spec)
        defined[name] = spec
    end
    return '%#' .. name .. '#'
end

--- The buffer a tab is named after: its current window, unless that shows a float or a sidebar
---@param tab integer tabpage handle
---@return integer buf
local function tab_buffer(tab)
    local current = vim.api.nvim_tabpage_get_win(tab)
    local wins = { current }
    vim.list_extend(wins, vim.api.nvim_tabpage_list_wins(tab))
    for _, win in ipairs(wins) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.api.nvim_win_get_config(win).relative == '' and vim.bo[buf].buftype == '' then
            return buf
        end
    end
    return vim.api.nvim_win_get_buf(current)
end

---@param buf integer
---@return string name file name, or the directory name for directories (oil)
local function tail(buf)
    local path = vim.api.nvim_buf_get_name(buf)
    if path == '' then
        return '[No Name]'
    end
    if path:sub(-1) == '/' then
        return vim.fs.basename(path:sub(1, -2)) .. '/'
    end
    return vim.fs.basename(path)
end

---@return string
function M.render()
    palette = palette or require('catppuccin.palettes').get_palette()
    local c = palette
    local devicons = require('nvim-web-devicons')
    local bar = c.mantle

    local tabs = vim.api.nvim_list_tabpages()
    local bufs, names, seen = {}, {}, {}
    for i, tab in ipairs(tabs) do
        bufs[i] = tab_buffer(tab)
        names[i] = tail(bufs[i])
        seen[names[i]] = (seen[names[i]] or 0) + 1
    end

    local current = vim.api.nvim_get_current_tabpage()
    local parts = {}
    for i, tab in ipairs(tabs) do
        local active = tab == current
        local suffix = active and 'Active' or 'Inactive'
        local number_bg = active and c.blue or c.overlay2
        local text_bg = active and c.surface1 or c.surface0
        local buf, name = bufs[i], names[i]

        -- same file name in several tabs: show the parent directory too
        if seen[name] > 1 and vim.api.nvim_buf_get_name(buf) ~= '' then
            local path = vim.api.nvim_buf_get_name(buf):gsub('/$', '') -- directories end in /
            local parent = vim.fs.basename(vim.fs.dirname(path))
            name = parent .. '/' .. name
        end
        if vim.fn.strchars(name) > MAX_TITLE then
            name = vim.fn.strcharpart(name, 0, MAX_TITLE - 1) .. '…'
        end

        local icon, icon_group = devicons.get_icon(tail(buf), nil, { default = true })
        icon_group = icon_group or 'Normal'
        local icon_fg = vim.api.nvim_get_hl(0, { name = icon_group, link = false }).fg

        local pill = {
            '%' .. i .. 'T', -- click to switch to this tab
            hl('TabPillCapNumber' .. suffix, { fg = number_bg, bg = bar }),
            CAP_LEFT,
            hl('TabPillNumber' .. suffix, { fg = c.crust, bg = number_bg, bold = active }),
            i .. ' ',
            hl('TabPillIcon' .. icon_group .. suffix, { fg = icon_fg, bg = text_bg }),
            ' ' .. icon,
            hl('TabPillText' .. suffix, { fg = c.text, bg = text_bg, bold = active }),
            ' ' .. name:gsub('%%', '%%%%'),
        }
        if vim.bo[buf].modified then
            vim.list_extend(pill, { hl('TabPillModified' .. suffix, { fg = c.peach, bg = text_bg }), ' ●' })
        end
        local counts = vim.diagnostic.count(buf)
        for _, severity in ipairs(severities) do
            local level, symbol, colour = severity[1], severity[2], severity[3]
            if counts[level] then
                local group = 'TabPill' .. colour .. suffix
                vim.list_extend(pill, { hl(group, { fg = c[colour], bg = text_bg }), ' ' .. symbol .. ' ' })
                pill[#pill + 1] = tostring(counts[level])
                break -- only the most severe
            end
        end
        vim.list_extend(pill, {
            hl('TabPillCapText' .. suffix, { fg = text_bg, bg = bar }),
            CAP_RIGHT,
            '%T',
            hl('TabPillBar', { bg = bar }),
            ' ',
        })
        parts[i] = table.concat(pill)
    end

    return hl('TabPillBar', { bg = bar }) .. ' ' .. table.concat(parts)
end

return M
