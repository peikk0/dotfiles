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

--- Delete the session of the current directory
function M.delete()
    local persistence = require('persistence')
    local file = persistence.current()
    if not vim.uv.fs_stat(file) then
        M.notify('No session to delete', vim.log.levels.WARN)
        return
    end
    local ok, err = os.remove(file)
    if not ok then
        M.notify('Could not delete the session: ' .. err, vim.log.levels.ERROR)
        return
    end
    persistence.stop() -- or quitting would write it again
    M.notify('Session deleted, and will not be saved on exit')
end

return M
