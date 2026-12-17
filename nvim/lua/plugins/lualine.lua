-- https://github.com/nvim-lualine/lualine.nvim
local diff_symbols = { added = ' ', modified = ' ', removed = ' ' }
local fileformat_symbols = { unix = '', dos = '', mac = '' }
local diagnostic_symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' }
local branch_icon = ''
local neovim_icon = ''
local spinner_frames = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }

-- Flat theme: no section backgrounds.
local function flat_theme(c)
    local function mode(colour)
        return {
            a = { fg = colour, bg = c.mantle, gui = 'bold' },
            b = { fg = c.sapphire, bg = c.mantle },
            c = { fg = c.text, bg = c.mantle },
        }
    end
    local grey = { fg = c.overlay1, bg = c.mantle, gui = '' }
    return {
        normal = mode(c.blue),
        insert = mode(c.green),
        visual = mode(c.mauve),
        replace = mode(c.red),
        command = mode(c.peach),
        terminal = mode(c.green),
        inactive = { a = grey, b = grey, c = grey },
    }
end

--- Open Diffview on the file of the clicked winbar, which may not be the focused window
local function open_file_diff()
    local win = vim.fn.getmousepos().winid
    if win ~= 0 then
        vim.api.nvim_set_current_win(win)
    end
    vim.cmd.DiffviewOpen('--selected-file=' .. vim.fn.fnameescape(vim.api.nvim_buf_get_name(0)))
end

-- The winbar describes a window and its file. Its colours are a gradient: blue to sapphire on
-- the left, teal back to blue on the right. Inactive windows set no colours,
-- so the grey of the theme applies
local function winbar(c, active)
    local function colour(fg)
        return active and { fg = fg } or nil
    end
    local teal = colour(c.teal)

    local breadcrumbs = {
        'navic',
        navic_opts = { highlight = active, separator = ' › ' }, -- icons coloured by kind
        color = colour(c.overlay2), -- the leading separator, navic colours the rest
        padding = { left = 0, right = 1 }, -- the file name already ends with a space
        fmt = function(location)
            return location ~= '' and '› ' .. location or ''
        end,
        cond = function() -- dropped first in narrow windows
            return vim.api.nvim_win_get_width(0) >= 100 and require('nvim-navic').is_available()
        end,
    }

    local right = {
        { 'diagnostics', symbols = diagnostic_symbols, colored = active },
        { 'diff', symbols = diff_symbols, colored = active, on_click = open_file_diff },
        { 'encoding', show_bomb = true, color = teal },
        { 'fileformat', symbols = fileformat_symbols, color = teal },
        { 'filetype', colored = active, color = colour(c.sky) },
    }

    return {
        lualine_c = {
            {
                'filetype',
                icon_only = true,
                colored = active,
                separator = '',
                padding = { left = 1, right = 0 },
            },
            {
                'filename',
                path = 1,
                symbols = { modified = '●' },
                color = colour(c.blue),
                padding = { left = 0, right = 1 }, -- the icon already ends with a space
            },
            breadcrumbs,
        },
        lualine_x = right,
        lualine_y = { 'progress' },
        -- the same blue in every mode, the end of the gradient
        lualine_z = {
            {
                function()
                    return '%-3l %-2v' -- line and column, with the powerline symbols
                end,
                color = active and { fg = c.blue, gui = '' } or nil, -- not bold, unlike the mode
            },
        },
    }
end

--- The repository root of the focused window's directory, or that directory outside a repository
local function project()
    local cwd = vim.fn.getcwd()
    local root = Snacks.git.get_root(cwd)
    local icon = root and '' or ''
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

---@param key string field of util.git_status.Status
---@return integer
local function git_status(key)
    local status = require('util.git_status').get()
    return status and status[key] or 0
end

-- The repository status, with the symbols, colours and order of the starship prompt
local function git_counts(c)
    -- ahead and behind are both maroon when the branches have diverged
    local function diverged_or(colour)
        return function()
            local diverged = git_status('ahead') > 0 and git_status('behind') > 0
            return { fg = diverged and c.maroon or colour }
        end
    end

    local function open_picker()
        Snacks.picker.git_status()
    end

    return vim.tbl_map(function(item)
        local key, symbol, colour = item[1], item[2], item[3]
        return counter(function()
            return git_status(key)
        end, {
            icon = symbol,
            padding = compact,
            color = type(colour) == 'function' and colour or { fg = colour },
            on_click = open_picker,
        })
    end, {
        { 'conflicted', '', c.red },
        { 'stashed', '', c.lavender },
        { 'deleted', '', c.red },
        { 'renamed', '', c.mauve },
        { 'modified', '', c.yellow },
        { 'staged', '', c.green },
        { 'untracked', '', c.sky },
        { 'ahead', '', diverged_or(c.teal) },
        { 'behind', '', diverged_or(c.peach) },
    })
end

--- The git operation in progress
local function git_state()
    local status = require('util.git_status').get()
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
local function test_counts(c)
    local function toggle_summary()
        require('neotest').summary.toggle()
    end

    local label = {
        function()
            local totals = test_totals()
            local any = totals.passed + totals.failed + totals.running > 0
            return any and '' or ''
        end,
        color = { fg = c.mauve },
        on_click = toggle_summary,
    }

    local function count(key, opts, prefix)
        opts.padding, opts.on_click = compact, toggle_summary
        return counter(function()
            return test_totals()[key]
        end, opts, prefix)
    end

    local function spinner()
        return spinner_frames[math.floor(vim.uv.hrtime() / 8e7) % #spinner_frames + 1]
    end

    return {
        label,
        count('passed', { icon = '', color = { fg = c.green } }),
        count('failed', { icon = '', color = { fg = c.red } }),
        count('running', { color = { fg = c.yellow } }, spinner),
    }
end

-- Pending plugin and tool updates
local function update_counts(c)
    return vim.tbl_map(function(item)
        local name, symbol, command = item[1], item[2], item[3]
        return counter(function()
            return require('util.updates')[name]()
        end, {
            icon = symbol,
            color = { fg = c.peach },
            on_click = function()
                vim.cmd[command]()
            end,
        })
    end, { { 'lazy', '󰒲', 'Lazy' }, { 'mason', '', 'Mason' } })
end

-- The statusline is global: it describes the editor and the project of the focused window
local function statusline(c)
    local peach = { fg = c.peach }

    local right = { { debug_status, icon = '', color = peach } }
    vim.list_extend(right, test_counts(c))
    vim.list_extend(right, {
        {
            'diagnostics',
            sources = { 'nvim_workspace_diagnostic' },
            symbols = diagnostic_symbols,
            on_click = function()
                Snacks.picker.diagnostics()
            end,
        },
        -- language servers of the focused window
        {
            'lsp_status',
            icon = '',
            color = { fg = c.sapphire },
            symbols = {
                done = '',
                spinner = spinner_frames,
            },
        },
    })
    vim.list_extend(right, update_counts(c)) -- right-most

    return {
        lualine_a = { { 'mode', icon = neovim_icon } },
        lualine_b = vim.list_extend({
            { project, color = { fg = c.sapphire } },
            {
                'branch',
                icon = branch_icon,
                color = { fg = c.sky },
                padding = { left = 1, right = 2 },
                on_click = function()
                    vim.cmd.Neogit()
                end,
            },
            { git_state, color = { fg = c.peach, gui = 'bold' }, padding = { left = 0, right = 1 } },
        }, git_counts(c)),
        lualine_c = {},
        lualine_x = right,
        lualine_y = {},
        lualine_z = {},
    }
end

-- Splits with their own winbar, or nothing to describe (floats never get one)
local no_winbar = {
    'snacks_dashboard',
    'snacks_layout_box',
    'snacks_terminal',
    'oil',
    'dap-view',
    'dap-view-term',
    'dap-repl',
    'neotest-summary',
    'neotest-output-panel',
    'trouble',
    'qf',
    'opencode',
    'opencode_output',
    'opencode_diff_list',
    'opencode_diff_messages',
    'NeogitStatus',
    'DiffviewFiles',
    'DiffviewFileHistory',
}

return {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-tree/nvim-web-devicons', 'SmiteshP/nvim-navic' },
    opts = function()
        local c = require('catppuccin.palettes').get_palette()

        return {
            options = {
                theme = flat_theme(c),
                component_separators = { left = '', right = '' },
                section_separators = { left = '', right = '' },
                globalstatus = true,
                disabled_filetypes = { winbar = no_winbar },
            },
            sections = statusline(c),
            winbar = winbar(c, true),
            inactive_winbar = winbar(c, false),
            tabline = {
                lualine_c = {
                    {
                        function()
                            return require('util.tabline').render()
                        end,
                        padding = 0,
                    },
                },
            },
        }
    end,
}
