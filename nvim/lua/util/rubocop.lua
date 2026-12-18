-- Which RuboCop to run, for its language server (plugins/lspconfig.lua) and formatter (plugins/conform.lua)
local M = {}

---@param root string directory of a Gemfile
---@return boolean
local function locks_rubocop(root)
    local file = io.open(root .. '/Gemfile.lock', 'r')
    if not file then
        return false
    end
    local lock = file:read('*a')
    file:close()
    return lock:find('\n    rubocop (', 1, true) ~= nil
end

--- The bundle's RuboCop, which sees the plugins of the project, when its Gemfile has one.
--- Otherwise the one installed by Mason.
---@param source integer|string buffer or path
---@return string command
---@return string[] args to put before those of RuboCop
function M.command(source)
    local root = vim.fs.root(source, 'Gemfile')
    if root and vim.fn.executable('bundle') == 1 and locks_rubocop(root) then
        return 'bundle', { 'exec', 'rubocop' }
    end
    return 'rubocop', {}
end

return M
