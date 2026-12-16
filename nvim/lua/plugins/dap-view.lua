-- https://github.com/igorlfs/nvim-dap-view

-- Workaround: nvim-dap-view sends its exception filters after `configurationDone`,
-- when the program is already running. codelldb deletes and re-creates all
-- exception breakpoints on each request, so a fast panic slips through the gap.
-- Send them during configuration instead: nvim-dap runs `before` listeners on
-- the reply to its own request, before it sends `configurationDone`.
local function early_exception_filters()
    local dap = require('dap')
    local ok, state = pcall(require, 'dap-view.state')
    local ok_exc, exceptions = pcall(require, 'dap-view.exceptions')
    local on_configuration_done = dap.listeners.after.configurationDone['dap-view']
    if not (ok and ok_exc and on_configuration_done) then
        vim.notify_once('dap-view internals changed: exception filter workaround disabled', vim.log.levels.WARN)
        return
    end
    ---@type table<dap.Session, true>
    local synced = setmetatable({}, { __mode = 'k' })

    ---@param session dap.Session
    local function send(session)
        local adapter = session.config.type
        local options = state.exceptions_options[adapter]
        if not options then
            return
        end
        -- dap-view annotates these with dap.ExceptionFilterOptions, which nvim-dap does not define
        ---@type table<string, {filterId: string, condition?: string}>
        local conditions = state.exception_filter_options_by_adapter[adapter] or {}
        local filters, filter_options = {}, {}
        for _, opt in ipairs(options) do
            local id = opt.exception_filter.filter
            if opt.enabled and conditions[id] then
                -- not in `filters` too, or codelldb also adds an unconditional breakpoint
                table.insert(filter_options, conditions[id])
            elseif opt.enabled then
                table.insert(filters, id)
            end
        end
        local args = { filters = filters, filterOptions = filter_options }
        -- the callback keeps request() from yielding
        session:request('setExceptionBreakpoints', args, function(err)
            if err then
                vim.notify('Error setting exception breakpoints: ' .. tostring(err), vim.log.levels.ERROR)
            end
        end)
    end

    dap.listeners.before.setExceptionBreakpoints['early-exception-filters'] = function(session)
        -- once per session: our own request gets a reply too
        if session.initialized or synced[session] then
            return
        end
        synced[session] = true
        local sent, err = pcall(send, session)
        if not sent then
            vim.notify_once('dap-view exception filter workaround failed: ' .. tostring(err), vim.log.levels.WARN)
        end
    end

    -- Keep dap-view's configurationDone handler, minus its late re-send
    dap.listeners.after.configurationDone['dap-view'] = function(...)
        local update = exceptions.update_exception_breakpoints_filters
        ---@diagnostic disable-next-line: duplicate-set-field
        exceptions.update_exception_breakpoints_filters = function() end
        local done, err = pcall(on_configuration_done, ...)
        exceptions.update_exception_breakpoints_filters = update
        if not done then
            vim.notify('dap-view: ' .. tostring(err), vim.log.levels.ERROR)
        end
    end
end

-- Set by rust_threads_filter(); called by the <Leader>ds keymap
---@type fun()?
local toggle_std_frames

-- Hide std frames (rust-src paths, mapped by rustaceanvim) in the Threads view
-- for Rust sessions. Sets dap-view's frame filter, so `f`/`o` can still change it.
local function rust_threads_filter()
    local ok, state = pcall(require, 'dap-view.state')
    if not ok or type(state.threads_filter) ~= 'string' then
        return
    end
    local FILTER = '/rustlib/src/rust/'
    -- Remembered until nvim restarts, so new Rust sessions follow the last toggle
    local hide_std = true

    local function is_auto()
        return state.threads_filter == FILTER and state.threads_filter_invert
    end
    ---@param on boolean
    local function set(on)
        state.threads_filter = on and FILTER or ''
        state.threads_filter_invert = on
    end
    local function refresh()
        if state.current_section == 'threads' then
            pcall(function()
                require('dap-view.views').switch_to_view('threads')
            end)
        end
    end

    require('dap').listeners.on_session['dap-view-rust-frames'] = function(_, new)
        if not new then
            return
        end
        local rust = vim.tbl_contains(new.config.sourceLanguages or {}, 'rust')
        if rust and hide_std and state.threads_filter == '' then
            set(true)
        elseif (not rust or not hide_std) and is_auto() then
            set(false)
        end
    end

    toggle_std_frames = function()
        if state.threads_filter ~= '' and not is_auto() then
            vim.notify('Custom frame filter active: change it with f in the Threads view', vim.log.levels.WARN)
            return
        end
        hide_std = not hide_std
        set(hide_std)
        refresh()
        vim.notify('Std frames: ' .. (hide_std and 'hidden' or 'shown'))
    end
end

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
    config = function(_, opts)
        require('dap-view').setup(opts)
        early_exception_filters()
        rust_threads_filter()
    end,
    keys = {
        { '<Leader>dv', '<Cmd>DapViewToggle<CR>', desc = 'DAP view toggle' },
        { '<Leader>dw', '<Cmd>DapViewWatch<CR>', mode = { 'n', 'x' }, desc = 'DAP add watch' },
        { '<Leader>dh', '<Cmd>DapViewHover<CR>', mode = { 'n', 'x' }, desc = 'DAP hover' },
        {
            '<Leader>ds',
            function()
                if toggle_std_frames then
                    toggle_std_frames()
                end
            end,
            desc = 'DAP toggle std frames',
        },
    },
}
