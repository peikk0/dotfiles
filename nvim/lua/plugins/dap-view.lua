-- https://github.com/igorlfs/nvim-dap-view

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
