-- https://github.com/mfussenegger/nvim-dap
return {
    'mfussenegger/nvim-dap',
    keys = {
        {
            '<F5>',
            function()
                require('dap').continue()
            end,
            desc = 'DAP continue',
        },
        {
            '<F10>',
            function()
                require('dap').step_over()
            end,
            desc = 'DAP step over',
        },
        {
            '<F11>',
            function()
                require('dap').step_into()
            end,
            desc = 'DAP step into',
        },
        {
            '<F12>',
            function()
                require('dap').step_out()
            end,
            desc = 'DAP step out',
        },
        {
            '<Leader>db',
            function()
                require('dap').toggle_breakpoint()
            end,
            desc = 'DAP toggle breakpoint',
        },
        {
            '<Leader>dB',
            function()
                vim.ui.input({ prompt = 'Condition: ' }, function(cond)
                    if cond then
                        require('dap').set_breakpoint(cond)
                    end
                end)
            end,
            desc = 'DAP conditional breakpoint',
        },
        {
            '<Leader>dl',
            function()
                require('dap').run_last()
            end,
            desc = 'DAP run last',
        },
        {
            '<Leader>dt',
            function()
                require('dap').terminate()
            end,
            desc = 'DAP terminate',
        },
        {
            '<Leader>dd',
            function()
                vim.cmd.RustLsp('debuggables')
            end,
            ft = 'rust',
            desc = 'Rust debuggables',
        },
        {
            '<Leader>dp',
            function()
                local session = require('dap').session()
                if not session then
                    vim.notify('No active debug session', vim.log.levels.WARN)
                    return
                end
                session:set_exception_breakpoints({ 'rust_panic' })
                vim.notify('Break on Rust panic: enabled')
            end,
            ft = 'rust',
            desc = 'DAP break on Rust panic',
        },
    },
    config = function()
        local sign = vim.fn.sign_define
        sign('DapBreakpoint', { text = '●', texthl = 'DapBreakpoint' })
        sign('DapBreakpointCondition', { text = '●', texthl = 'DapBreakpointCondition' })
        sign('DapLogPoint', { text = '◆', texthl = 'DapLogPoint' })
    end,
}
