-- Session helpers around persistence.nvim, shared by its keymaps and the dashboard
local M = {}

---@param message string
---@param level? integer vim.log.levels
function M.notify(message, level)
    vim.notify(message, level or vim.log.levels.INFO, { title = 'Session' })
end

--- persistence.load() is silent when there is nothing to load
---@param opts? { last?: boolean }
function M.restore(opts)
    local loaded = false
    local id = vim.api.nvim_create_autocmd('User', {
        pattern = 'PersistenceLoadPost',
        callback = function()
            loaded = true
        end,
    })
    require('persistence').load(opts)
    vim.api.nvim_del_autocmd(id)
    if not loaded then
        M.notify('No session to restore', vim.log.levels.WARN)
    end
end

return M
