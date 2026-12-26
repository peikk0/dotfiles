-- mise config files, for the highlighting of the scripts embedded in them
local M = {}

local patterns = {
    '/%.?mise[^/]*%.toml$', -- mise.toml, .mise.toml, mise.<env>.toml, mise.local.toml
    '/%.?mise/config[^/]*%.toml$',
    '/%.?mise/conf%.d/[^/]+%.toml$',
}

---@param buf integer
---@return boolean
function M.is_config(buf)
    local path = vim.fs.normalize(vim.api.nvim_buf_get_name(buf))
    for _, pattern in ipairs(patterns) do
        if path:find(pattern) then
            return true
        end
    end
    return false
end

return M
