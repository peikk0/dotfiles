-- https://github.com/igorlfs/nvim-dap-view

return {
    'igorlfs/nvim-dap-view',
    dependencies = { 'mfussenegger/nvim-dap' },
    -- loaded with nvim-dap, so auto_toggle hooks the session start
    lazy = true,
    ---@module 'dap-view'
    ---@type dapview.Config
    opts = {
        auto_toggle = true,
        winbar = {
            sections = { 'watches', 'scopes', 'exceptions', 'breakpoints', 'threads', 'repl', 'console' },
            default_section = 'scopes',
            controls = { enabled = true },
        },
        windows = {
            terminal = { hide = { 'codelldb' } },
        },
        virtual_text = { enabled = true },
    },
    keys = {
        { '<Leader>dv', '<Cmd>DapViewToggle<CR>', desc = 'DAP view toggle' },
        { '<Leader>dw', '<Cmd>DapViewWatch<CR>', mode = { 'n', 'x' }, desc = 'DAP add watch' },
        { '<Leader>dh', '<Cmd>DapViewHover<CR>', mode = { 'n', 'x' }, desc = 'DAP hover' },
    },
}
