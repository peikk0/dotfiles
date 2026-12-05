-- https://github.com/igorlfs/nvim-dap-view

-- Workaround for two nvim-dap-view exception filter problems with codelldb.
-- Remove once dap-view handles `capabilities` events itself.
--
-- 1. dap-view reads exception filters only once per adapter, from the
--    `initialize` response. codelldb sends its language-specific filters
--    (rust_panic for sourceLanguages = { 'rust' }) later in a `capabilities`
--    event, so dap-view kept showing, and re-sending, the C++ ones.
--    Rebuild its list from session.capabilities, which nvim-dap keeps up to date.
--
-- 2. dap-view re-sends the filters after `configurationDone`, when the program
--    is already running. codelldb deletes and re-creates all exception
--    breakpoints on each request, so a fast panic can slip through the gap.
--    Make nvim-dap send dap-view's choices during configuration, and skip
--    re-sends that would not change anything.
--    Limitation: nvim-dap's first request cannot carry exception conditions,
--    so conditional filters are still sent after the program starts.
local function sync_exception_filters()
    local dap = require('dap')
    -- dap-view registers its listeners under the 'dap-view' key
    if dap.listeners.after.event_capabilities['dap-view'] then
        vim.notify_once(
            'dap-view now handles capabilities events: remove the exception filter workaround',
            vim.log.levels.INFO
        )
        return
    end
    local ok, state = pcall(require, 'dap-view.state')
    local ok_exc, exceptions = pcall(require, 'dap-view.exceptions')
    if not (ok and ok_exc) or type(exceptions.update_exception_breakpoints_filters) ~= 'function' then
        vim.notify_once('dap-view internals changed: exception filter workaround disabled', vim.log.levels.WARN)
        return
    end
    -- Enabled state per adapter and filter id, kept across sessions and languages
    local remembered = {}
    -- Last request sent to each session (weak keys: dropped with the session)
    ---@type table<dap.Session, {filters: string[], has_options: boolean}>
    local sent = setmetatable({}, { __mode = 'k' })

    ---@param adapter string
    ---@return string[]
    local function enabled_filters(adapter)
        local filters = {}
        for _, opt in ipairs(state.exceptions_options[adapter] or {}) do
            if opt.enabled then
                table.insert(filters, opt.exception_filter.filter)
            end
        end
        table.sort(filters)
        return filters
    end

    -- nvim-dap sends these while configuring a new session, before the program runs
    ---@param adapter string
    local function set_defaults(adapter)
        if state.exceptions_options[adapter] then
            -- nvim-dap accepts 'default' or a list of filter ids; lua-ls infers string from the fallback
            ---@diagnostic disable-next-line: assign-type-mismatch
            dap.defaults[adapter].exception_breakpoints = enabled_filters(adapter)
        end
    end

    ---@return dap.Session[]
    local function all_sessions()
        local ok_tr, traversal = pcall(require, 'dap-view.tree.traversal')
        if ok_tr then
            return traversal.flatten_sessions(dap.sessions(), true)
        end
        return vim.tbl_values(dap.sessions())
    end

    -- True when every initialised session of the adapter already has the wanted filters
    ---@param adapter string
    ---@return boolean
    local function up_to_date(adapter)
        set_defaults(adapter)
        local wanted = enabled_filters(adapter)
        -- Conditions on enabled filters travel as filterOptions; always let dap-view send those
        -- dap-view annotates these with dap.ExceptionFilterOptions, which nvim-dap does not define
        ---@type table<string, {filterId: string, condition?: string}>
        local filter_options = state.exception_filter_options_by_adapter[adapter] or {}
        for _, opt in pairs(filter_options) do
            if vim.tbl_contains(wanted, opt.filterId) then
                return false
            end
        end
        for _, session in pairs(all_sessions()) do
            if session.config.type == adapter and session.initialized then
                local last = sent[session]
                -- A previous request with filterOptions must be replaced to clear its conditions
                if not last or last.has_options or not vim.deep_equal(last.filters, wanted) then
                    return false
                end
            end
        end
        return true
    end

    -- Only let dap-view send when a session's filters would actually change.
    -- On any error, fall back to dap-view's own behaviour.
    local original_update = exceptions.update_exception_breakpoints_filters
    ---@diagnostic disable-next-line: duplicate-set-field
    exceptions.update_exception_breakpoints_filters = function(...)
        local adapter = state.current_adapter
        if adapter then
            local ok_check, skip = pcall(up_to_date, adapter)
            if ok_check and skip then
                return
            end
            -- Forget what was sent until the adapter confirms the new request.
            -- Otherwise a second toggle while this one is in flight could be skipped,
            -- and a failed request would never be retried.
            for session in pairs(sent) do
                if session.config.type == adapter then
                    sent[session] = nil
                end
            end
        end
        return original_update(...)
    end

    dap.listeners.after.setExceptionBreakpoints['dap-view-exception-filters'] = function(session, err, _, request)
        if not err and request then
            local filters = vim.deepcopy(request.filters or {})
            table.sort(filters)
            sent[session] = {
                filters = filters,
                has_options = not vim.tbl_isempty(request.filterOptions or {})
                    or not vim.tbl_isempty(request.exceptionOptions or {}),
            }
        end
    end

    ---@param session dap.Session
    local function rebuild(session)
        local filters = session.capabilities and session.capabilities.exceptionBreakpointFilters
        if not filters then
            return
        end
        local adapter = session.config.type
        remembered[adapter] = remembered[adapter] or {}
        local enabled = remembered[adapter]
        for _, opt in ipairs(state.exceptions_options[adapter] or {}) do
            enabled[opt.exception_filter.filter] = opt.enabled
        end
        state.exceptions_options[adapter] = vim.iter(filters)
            :map(function(filter)
                local on = enabled[filter.filter]
                if on == nil then
                    on = filter.default == true
                end
                return { enabled = on, exception_filter = filter }
            end)
            :totable()
        set_defaults(adapter)
        -- Only re-send for a capabilities change at runtime. A starting session is
        -- configured by nvim-dap from the defaults, and re-sending here would push
        -- its initial (C++) filters to other running sessions of the same adapter.
        if session.initialized then
            exceptions.update_exception_breakpoints_filters()
        end
        if state.current_section == 'exceptions' then
            require('dap-view.exceptions.view').show()
        end
    end

    -- Never let a change in dap-view internals raise errors inside nvim-dap's listeners
    ---@param session dap.Session
    local function sync(session)
        local ok_sync, err = pcall(rebuild, session)
        if not ok_sync then
            vim.notify_once('dap-view exception filter workaround failed: ' .. tostring(err), vim.log.levels.WARN)
        end
    end

    dap.listeners.after.initialize['dap-view-exception-filters'] = sync
    dap.listeners.after.event_capabilities['dap-view-exception-filters'] = sync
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
        sync_exception_filters()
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
