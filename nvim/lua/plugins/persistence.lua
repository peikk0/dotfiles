-- https://github.com/folke/persistence.nvim

local function notify(...)
    require('util.session').notify(...)
end

return {
    'folke/persistence.nvim',
    event = 'BufReadPre',
    ---@module 'persistence'
    ---@type Persistence.Config
    opts = {
        branch = false, -- one session per directory
    },
    config = function(_, opts)
        require('persistence').setup(opts)
        vim.api.nvim_create_autocmd('User', {
            group = vim.api.nvim_create_augroup('persistence_notify', { clear = true }),
            pattern = 'PersistenceLoadPost',
            callback = function()
                notify('Session restored: ' .. vim.fn.fnamemodify(vim.fn.getcwd(), ':~'))
            end,
        })
    end,
    keys = {
        {
            '<Leader>qs',
            function()
                require('util.session').restore()
            end,
            desc = 'Restore session (cwd)',
        },
        {
            '<Leader>qS',
            function()
                require('persistence').select()
            end,
            desc = 'Select session',
        },
        {
            '<Leader>ql',
            function()
                require('util.session').restore({ last = true })
            end,
            desc = 'Restore last session',
        },
        {
            '<Leader>qd',
            function()
                require('persistence').stop()
                notify('Session will not be saved on exit')
            end,
            desc = "Don't save current session",
        },
        {
            '<Leader>qx',
            function()
                local persistence = require('persistence')
                local file = persistence.current()
                if not vim.uv.fs_stat(file) then
                    notify('No session to delete', vim.log.levels.WARN)
                    return
                end
                local ok, err = os.remove(file)
                if not ok then
                    notify('Could not delete the session: ' .. err, vim.log.levels.ERROR)
                    return
                end
                persistence.stop() -- or quitting would write it again
                notify('Session deleted, and will not be saved on exit')
            end,
            desc = 'Delete session (cwd)',
        },
    },
}
