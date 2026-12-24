-- Tab pages as flat labels (a lualine tabline component)
-- The MyTabLabel* highlight groups are set in plugins/catppuccin.lua. The groups used here have
-- no background, so the tabline one shows through
local symbols = require('util.lualine.symbols')

local M = {}

local MAX_TITLE = 30

local severities = {
    { vim.diagnostic.severity.ERROR, vim.trim(symbols.diagnostics.error), 'DiagnosticSignError' },
    { vim.diagnostic.severity.WARN, vim.trim(symbols.diagnostics.warn), 'DiagnosticSignWarn' },
    { vim.diagnostic.severity.INFO, vim.trim(symbols.diagnostics.info), 'DiagnosticSignInfo' },
    { vim.diagnostic.severity.HINT, vim.trim(symbols.diagnostics.hint), 'DiagnosticSignHint' },
}

---@param group string highlight group
---@param text string
---@return string statusline item
local function hl(group, text)
    return '%#' .. group .. '#' .. text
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
    local devicons = require('nvim-web-devicons')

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
        -- number and name share one colour, the icon and statuses keep their own
        local text = tab == current and 'MyTabLabelActive' or 'MyTabLabelInactive'
        local buf, name = bufs[i], names[i]
        local icon, icon_group = devicons.get_icon(name, nil, { default = true })

        -- same file name in several tabs: show the parent directory too
        if seen[name] > 1 and vim.api.nvim_buf_get_name(buf) ~= '' then
            local path = vim.api.nvim_buf_get_name(buf):gsub('/$', '') -- directories end in /
            name = vim.fs.basename(vim.fs.dirname(path)) .. '/' .. name
        end
        if vim.fn.strchars(name) > MAX_TITLE then
            name = vim.fn.strcharpart(name, 0, MAX_TITLE - 1) .. '…'
        end

        local label = {
            '%' .. i .. 'T', -- click to switch to this tab
            hl(text, ' ' .. i .. '│'),
            hl(icon_group or 'Normal', icon),
            hl(text, ' ' .. name:gsub('%%', '%%%%')),
        }
        if vim.bo[buf].modified then
            label[#label + 1] = hl('MyTabLabelModified', ' ' .. symbols.modified)
        end
        local counts = vim.diagnostic.count(buf)
        for _, severity in ipairs(severities) do
            local level, symbol, group = severity[1], severity[2], severity[3]
            if counts[level] then
                label[#label + 1] = hl(group, ' ' .. symbol .. ' ' .. counts[level])
                break -- only the most severe
            end
        end
        label[#label + 1] = ' %T'
        parts[i] = table.concat(label)
    end

    return table.concat(parts)
end

return M
