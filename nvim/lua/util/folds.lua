-- Folding: which fold expression a window uses, and the fold text
local M = {}

local MAX_COLS = 200 -- only highlight the start of very long lines

---Highlight groups for the first `len` columns of `row` (0-based), from one treesitter query
---@return table<integer, string> groups indexed by 0-based column
local function ts_highlights(bufnr, row, len)
    local groups = {} ---@type table<integer, string>
    -- later captures overwrite earlier ones: the last capture wins (highest priority)
    for _, c in ipairs(vim.treesitter.get_captures(bufnr, row)) do
        local first = c.row < row and 0 or c.col
        local last = c.end_row > row and len or math.min(c.end_col, len)
        local group = ('@%s.%s'):format(c.capture, c.lang)
        for col = first, last - 1 do
            groups[col] = group
        end
    end
    return groups
end

---Highlight groups for the first `len` columns of `row` (0-based), from regex syntax
---@return table<integer, string> groups indexed by 0-based column
local function syntax_highlights(row, len)
    local groups = {} ---@type table<integer, string>
    for col = 0, len - 1 do
        local id = vim.fn.synIDtrans(vim.fn.synID(row + 1, col + 1, 1))
        local name = id > 0 and vim.fn.synIDattr(id, 'name') or ''
        groups[col] = name ~= '' and name or nil
    end
    return groups
end

function M.foldtext()
    local bufnr = vim.api.nvim_get_current_buf()
    local row = vim.v.foldstart - 1
    local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1] or ''
    local use_ts = vim.treesitter.highlighter.active[bufnr] ~= nil
    local tab = string.rep(' ', vim.bo[bufnr].tabstop)

    local chunks = {} ---@type [string, string?][]
    local len = math.min(#line, MAX_COLS)
    local groups = use_ts and ts_highlights(bufnr, row, len) or syntax_highlights(row, len)
    local start = 1
    local cur = groups[0] ---@type string?
    for col = 2, len + 1 do
        local hl = col <= len and groups[col - 1] or nil
        if col > len or hl ~= cur then
            chunks[#chunks + 1] = { (line:sub(start, col - 1):gsub('\t', tab)), cur }
            start, cur = col, hl
        end
    end
    if #line > MAX_COLS then
        chunks[#chunks + 1] = { (line:sub(MAX_COLS + 1):gsub('\t', tab)) }
    end

    local count = vim.v.foldend - vim.v.foldstart + 1
    chunks[#chunks + 1] = { ('  ⋯ %d lines'):format(count), 'Comment' }
    return chunks
end

-- Fold expressions must be strings: sessions cannot save Lua functions
local TREESITTER = 'v:lua.vim.treesitter.foldexpr()'
local LSP = 'v:lua.vim.lsp.foldexpr()'

--- Whether no fold method was set already (modeline, ftplugin)
---@param win integer
local function is_unset(win)
    local method = vim.wo[win].foldmethod
    -- 'expr' without an expression comes from a session saved without it
    return method == 'manual' or (method == 'expr' and vim.wo[win].foldexpr == '0')
end

---@param win integer
---@param foldexpr string
local function set_foldexpr(win, foldexpr)
    vim.wo[win][0].foldmethod = 'expr'
    vim.wo[win][0].foldexpr = foldexpr
    vim.wo[win][0].foldlevel = 99 -- all folds open
end

--- Treesitter folds, available as soon as the file is read
---@param win integer
function M.use_treesitter(win)
    if is_unset(win) then
        set_foldexpr(win, TREESITTER)
    end
end

--- LSP folds, replacing the treesitter ones
---@param win integer
function M.use_lsp(win)
    if is_unset(win) or (vim.wo[win].foldmethod == 'expr' and vim.wo[win].foldexpr == TREESITTER) then
        set_foldexpr(win, LSP)
    end
end

return M
