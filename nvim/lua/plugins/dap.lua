-- https://github.com/mfussenegger/nvim-dap
return {
    'mfussenegger/nvim-dap',
    dependencies = {
        -- load the UI with dap, so its auto_toggle hooks the session start
        'igorlfs/nvim-dap-view',
    },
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
    },
    config = function()
        local sign = vim.fn.sign_define
        sign('DapBreakpoint', { text = '●', texthl = 'DapBreakpoint' })
        sign('DapBreakpointCondition', { text = '●', texthl = 'DapBreakpointCondition' })
        sign('DapLogPoint', { text = '◆', texthl = 'DapLogPoint' })

        -- On exceptions (Rust panics), jump to the first frame in the project
        -- instead of std's panic machinery.
        -- codelldb reports exception breakpoint hits (rust_panic is a regex
        -- breakpoint) as reason 'breakpoint', so match their ids instead.
        local dap = require('dap')
        ---@type table<dap.Session, table<integer, true>>
        local exception_bp_ids = setmetatable({}, { __mode = 'k' })
        -- Thread id of the pending exception stop per session
        ---@type table<dap.Session, integer>
        local exception_stops = setmetatable({}, { __mode = 'k' })
        dap.listeners.after.setExceptionBreakpoints['jump-to-user-frame'] = function(session, err, response)
            if err then
                return
            end
            local ids = {}
            for _, bp in ipairs(response and response.breakpoints or {}) do
                if bp.id then
                    ids[bp.id] = true
                end
            end
            exception_bp_ids[session] = ids
        end
        dap.listeners.before.event_stopped['jump-to-user-frame'] = function(session, body)
            local hit = body.reason == 'exception'
            local ids = exception_bp_ids[session] or {}
            for _, id in ipairs(body.hitBreakpointIds or {}) do
                hit = hit or ids[id] == true
            end
            exception_stops[session] = hit and body.threadId or nil
        end
        dap.listeners.after.stackTrace['jump-to-user-frame'] = function(session, err, response, request)
            local thread_id = exception_stops[session]
            if not thread_id or not request or request.threadId ~= thread_id then
                return
            end
            exception_stops[session] = nil
            -- Only act on the stack trace nvim-dap just used to jump. It may skip
            -- jumping (another thread already stopped) or never request one.
            if
                err
                or not response
                or session.stopped_thread_id ~= thread_id
                or not vim.tbl_contains(response.stackFrames or {}, session.current_frame)
            then
                return
            end
            local root = vim.fs.normalize(session.config.cwd or vim.fn.getcwd())
            for _, frame in ipairs(response.stackFrames or {}) do
                local path = frame.source and frame.source.path
                if path and vim.startswith(vim.fs.normalize(path), root .. '/') then
                    if frame ~= session.current_frame then
                        session:_frame_set(frame)
                    end
                    return
                end
            end
        end
    end,
}
