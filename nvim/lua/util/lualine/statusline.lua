-- Content of the statusline (lualine sections) and the lualine theme of both bars, see plugins/lualine.lua
local symbols = require('util.lualine.symbols')

local M = {}

-- Flat theme: no section backgrounds. Colours are highlight groups, set by the colorscheme config
local function mode(group)
    return { a = group, b = 'BarSecondary', c = 'BarText' }
end

M.theme = {
    normal = mode('BarModeNormal'),
    insert = mode('BarModeInsert'),
    visual = mode('BarModeVisual'),
    replace = mode('BarModeReplace'),
    command = mode('BarModeCommand'),
    terminal = mode('BarModeTerminal'),
    inactive = { a = 'BarInactive', b = 'BarInactive', c = 'BarInactive' },
}

--- The repository root of the focused window's directory, or that directory outside a repository
local function project()
    local cwd = vim.fn.getcwd()
    local root = Snacks.git.get_root(cwd)
    local icon = root and symbols.repository or symbols.directory
    return icon .. ' ' .. vim.fs.basename(root or cwd):gsub('%%', '%%%%')
end

--- A statusline component showing a count, hidden when it is zero
---@param value fun(): integer
---@param opts table lualine component options
---@param prefix? fun(): string printed before the count, for symbols that change
local function counter(value, opts, prefix)
    return vim.tbl_extend('keep', opts, {
        function() -- an empty string hides the component
            local n = value()
            if n == 0 then
                return ''
            end
            return prefix and prefix() .. ' ' .. n or tostring(n)
        end,
    })
end

local compact = { left = 0, right = 1 } -- one space between counts

---@param key string field of util.git.Status
---@return integer
local function git_status(key)
    local status = require('util.git').status()
    return status and status[key] or 0
end

-- The repository status, with the symbols and order of the starship prompt
local function git_counts()
    -- ahead and behind look the same when the branches have diverged
    local function diverged_or(group)
        return function()
            local diverged = git_status('ahead') > 0 and git_status('behind') > 0
            return diverged and 'StatuslineGitDiverged' or group
        end
    end

    local function open_picker()
        Snacks.picker.git_status()
    end

    return vim.tbl_map(function(item)
        local key, colour = item[1], item[2]
        return counter(function()
            return git_status(key)
        end, {
            icon = symbols.git[key],
            padding = compact,
            color = colour,
            on_click = open_picker,
        })
    end, {
        { 'conflicted', 'StatuslineGitConflicted' },
        { 'stashed', 'StatuslineGitStashed' },
        { 'deleted', 'StatuslineGitDeleted' },
        { 'renamed', 'StatuslineGitRenamed' },
        { 'modified', 'StatuslineGitModified' },
        { 'staged', 'StatuslineGitStaged' },
        { 'untracked', 'StatuslineGitUntracked' },
        { 'ahead', diverged_or('StatuslineGitAhead') },
        { 'behind', diverged_or('StatuslineGitBehind') },
    })
end

--- The git operation in progress
local function git_state()
    local status = require('util.git').status()
    return status and status.state and ('(%s)'):format(status.state) or ''
end

--- The debug session, while there is one
local function debug_status()
    local dap = package.loaded['dap']
    return dap and dap.session() and dap.status():gsub('%%', '%%%%') or ''
end

local tests = { time = 0, passed = 0, failed = 0, running = 0 }

--- Number of tests in each state over all adapters, once neotest has been used.
--- Counted once for all the components of a redraw.
local function test_totals()
    local now = vim.uv.now()
    local neotest = package.loaded['neotest']
    if not neotest or tests.time == now then -- uv.now() is the same for a whole redraw
        return tests
    end
    tests = { time = now, passed = 0, failed = 0, running = 0 }
    pcall(function()
        for _, adapter in ipairs(neotest.state.adapter_ids()) do
            local counts = neotest.state.status_counts(adapter) or {}
            for _, key in ipairs({ 'passed', 'failed', 'running' }) do
                tests[key] = tests[key] + (counts[key] or 0)
            end
        end
    end)
    return tests
end

-- Test results of the project: passed, failed and running
local function test_counts()
    local function toggle_summary()
        require('neotest').summary.toggle()
    end

    local label = {
        function()
            local totals = test_totals()
            local any = totals.passed + totals.failed + totals.running > 0
            return any and symbols.tests.label or ''
        end,
        color = 'StatuslineTests',
        on_click = toggle_summary,
    }

    local function count(key, opts, prefix)
        opts.padding, opts.on_click = compact, toggle_summary
        return counter(function()
            return test_totals()[key]
        end, opts, prefix)
    end

    local function spinner()
        return symbols.spinner[math.floor(vim.uv.hrtime() / 8e7) % #symbols.spinner + 1]
    end

    return {
        label,
        count('passed', { icon = symbols.tests.passed, color = 'StatuslineTestsPassed' }),
        count('failed', { icon = symbols.tests.failed, color = 'StatuslineTestsFailed' }),
        count('running', { color = 'StatuslineTestsRunning' }, spinner),
    }
end

-- Pending plugin and tool updates
local function update_counts()
    return vim.tbl_map(function(item)
        local name, command = item[1], item[2]
        return counter(function()
            return require('util.lualine.updates')[name]()
        end, {
            icon = symbols.updates[name],
            color = 'StatuslineUpdates',
            on_click = function()
                vim.cmd[command]()
            end,
        })
    end, { { 'parsers', 'TSUpdate' }, { 'lazy', 'Lazy' }, { 'mason', 'Mason' } })
end

-- The statusline is global: it describes the editor and the project of the focused window
function M.sections()
    return {
        lualine_a = { { 'mode', icon = symbols.neovim } },
        lualine_b = vim.list_extend({
            { project, color = 'StatuslineProject' },
            {
                'branch',
                icon = symbols.branch,
                color = 'StatuslineBranch',
                padding = { left = 1, right = 2 },
                on_click = function()
                    vim.cmd.Neogit()
                end,
            },
            { git_state, color = 'StatuslineGitState', padding = { left = 0, right = 1 } },
        }, git_counts()),
        lualine_c = {},
        lualine_x = vim.list_extend({
            { debug_status, icon = symbols.debug, color = 'StatuslineDebug' },
        }, test_counts()),
        lualine_y = {
            {
                'diagnostics',
                sources = { 'nvim_workspace_diagnostic' },
                symbols = symbols.diagnostics,
                on_click = function()
                    Snacks.picker.diagnostics()
                end,
            },
            -- language servers of the focused window
            {
                'lsp_status',
                icon = symbols.lsp,
                color = 'StatuslineLsp',
                symbols = {
                    done = symbols.done,
                    spinner = symbols.spinner,
                },
            },
        },
        lualine_z = update_counts(),
    }
end

return M
