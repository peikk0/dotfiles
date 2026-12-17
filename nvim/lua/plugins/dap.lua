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

        local dap = require('dap')

        -- Hide the Rust standard library, which rustaceanvim maps to the rustup toolchain.
        -- dap-view hides subtle frames in its Threads tab; press `t` there to show them again
        local subtle_paths = { '/rustlib/src/rust/' }
        dap.listeners.before.stackTrace['mark-subtle-frames'] = function(_, err, response)
            if err or not response then
                return
            end
            for _, frame in ipairs(response.stackFrames or {}) do
                local path = frame.source and frame.source.path
                for _, subtle_path in ipairs(subtle_paths) do
                    if path and path:find(subtle_path, 1, true) then
                        frame.presentationHint = 'subtle'
                    end
                end
            end
        end

        -- A panic stops deep inside std, so nvim-dap lands on a frame that isn't ours.
        -- Move to the first frame we can edit instead
        ---@type table<dap.Session, true>
        local stepping = setmetatable({}, { __mode = 'k' })
        dap.listeners.before.event_stopped['jump-to-user-frame'] = function(session, body)
            -- Stepping in is deliberate, so leave it alone
            stepping[session] = body.reason == 'step' or nil
        end
        ---@param frame dap.StackFrame?
        ---@return boolean
        local function is_user_frame(frame)
            -- A frame without a path is disassembly (`sourceReference` only)
            return frame ~= nil and frame.presentationHint ~= 'subtle' and (frame.source and frame.source.path) ~= nil
        end
        dap.listeners.after.stackTrace['jump-to-user-frame'] = function(session, err, response)
            local current = session.current_frame
            if err or not response or stepping[session] or is_user_frame(current) then
                return
            end
            -- nvim-dap sets `current_frame` from this response before after-listeners run,
            -- so anything else is a stack trace it did not jump with
            if not current or not vim.tbl_contains(response.stackFrames or {}, current) then
                return
            end
            for _, frame in ipairs(response.stackFrames) do
                if is_user_frame(frame) then
                    session:_frame_set(frame)
                    return
                end
            end
        end
    end,
}
