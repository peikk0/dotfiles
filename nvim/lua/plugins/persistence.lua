-- https://github.com/folke/persistence.nvim
return {
    'folke/persistence.nvim',
    event = 'BufReadPre',
    ---@module 'persistence'
    ---@type Persistence.Config
    opts = {
        branch = false, -- one session per directory
    },
    keys = {
        {
            '<Leader>qs',
            function()
                require('persistence').load()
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
                require('persistence').load({ last = true })
            end,
            desc = 'Restore last session',
        },
        {
            '<Leader>qd',
            function()
                require('persistence').stop()
            end,
            desc = "Don't save current session",
        },
    },
}
