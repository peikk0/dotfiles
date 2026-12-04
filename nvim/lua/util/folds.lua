-- Fold text: the fold's first line with its highlighting, plus a line count
local M = {}

local MAX_COLS = 200 -- only highlight the start of very long lines

---@return string? highlight group at (row, col), 0-based
local function hl_at(bufnr, row, col, use_ts)
    if use_ts then
        local captures = vim.treesitter.get_captures_at_pos(bufnr, row, col)
        local c = captures[#captures] -- last capture wins (highest priority)
        return c and ('@%s.%s'):format(c.capture, c.lang) or nil
    end
    local id = vim.fn.synIDtrans(vim.fn.synID(row + 1, col + 1, 1))
    local name = id > 0 and vim.fn.synIDattr(id, 'name') or ''
    return name ~= '' and name or nil
end

function M.foldtext()
    local bufnr = vim.api.nvim_get_current_buf()
    local row = vim.v.foldstart - 1
    local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1] or ''
    local use_ts = vim.treesitter.highlighter.active[bufnr] ~= nil
    local tab = string.rep(' ', vim.bo[bufnr].tabstop)

    local chunks = {} ---@type [string, string?][]
    local len = math.min(#line, MAX_COLS)
    local start, cur = 1, hl_at(bufnr, row, 0, use_ts)
    for col = 2, len + 1 do
        local hl = col <= len and hl_at(bufnr, row, col - 1, use_ts) or nil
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

return M
