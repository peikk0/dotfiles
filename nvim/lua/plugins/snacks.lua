-- https://github.com/folke/snacks.nvim

-- Project directories (dashboard project list and <Leader>fp picker)
local project_roots = { '~/projects', '~/src' }

---@param dir string
local function in_project_roots(dir)
    for _, root in ipairs(project_roots) do
        root = vim.fs.normalize(root)
        if dir == root or vim.startswith(dir, root .. '/') then
            return true
        end
    end
    return false
end

-- Read once: vim.env is not allowed in the picker's fast-event context
local tmp_dir = vim.fs.normalize(vim.env.TMPDIR or '/tmp') .. '/'

-- Git's editor scratch files (COMMIT_EDITMSG, MERGE_MSG, rebase todo, ...) and temp files
-- '.git/' also matches bare repos (any directory named <name>.git)
---@param file string
local function is_temporary(file)
    return file:find('.git/', 1, true) ~= nil or vim.startswith(file, '/tmp/') or vim.startswith(file, tmp_dir)
end

return {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    keys = {
        -- Top pickers & explorer
        {
            '<Leader><Space>',
            function()
                Snacks.picker.smart()
            end,
            desc = 'Smart find files',
        },
        {
            '<Leader>,',
            function()
                Snacks.picker.buffers()
            end,
            desc = 'Buffers',
        },
        {
            '<Leader>/',
            function()
                Snacks.picker.grep()
            end,
            desc = 'Grep',
        },
        {
            '<Leader>:',
            function()
                Snacks.picker.command_history()
            end,
            desc = 'Command history',
        },
        {
            '<Leader>n',
            function()
                Snacks.picker.notifications()
            end,
            desc = 'Notification history',
        },
        {
            '<Leader>e',
            function()
                Snacks.explorer()
            end,
            desc = 'File explorer',
        },
        {
            '<Leader>un',
            function()
                Snacks.notifier.hide()
            end,
            desc = 'Dismiss all notifications',
        },
        -- Find
        {
            '<Leader>fb',
            function()
                Snacks.picker.buffers()
            end,
            desc = 'Buffers',
        },
        {
            '<Leader>fc',
            function()
                Snacks.picker.files({ cwd = vim.fn.stdpath('config') })
            end,
            desc = 'Find config file',
        },
        {
            '<Leader>ff',
            function()
                Snacks.picker.files()
            end,
            desc = 'Find files',
        },
        {
            '<Leader>fg',
            function()
                Snacks.picker.git_files()
            end,
            desc = 'Find git files',
        },
        {
            '<Leader>fp',
            function()
                Snacks.picker.projects()
            end,
            desc = 'Projects',
        },
        {
            '<Leader>fr',
            function()
                Snacks.picker.recent()
            end,
            desc = 'Recent',
        },
        {
            '<Leader>ft',
            function()
                Snacks.picker.select(vim.fn.getcompletion('', 'filetype'), {
                    prompt = 'Filetype',
                }, function(ft)
                    if ft then
                        vim.bo.filetype = ft
                    end
                end)
            end,
            desc = 'Select filetype',
        },
        -- Git
        {
            '<Leader>gb',
            function()
                Snacks.picker.git_branches()
            end,
            desc = 'Git branches',
        },
        {
            '<Leader>gl',
            function()
                Snacks.picker.git_log()
            end,
            desc = 'Git log',
        },
        {
            '<Leader>gL',
            function()
                Snacks.picker.git_log_line()
            end,
            desc = 'Git log line',
        },
        {
            '<Leader>gs',
            function()
                Snacks.picker.git_status()
            end,
            desc = 'Git status',
        },
        {
            '<Leader>gS',
            function()
                Snacks.picker.git_stash()
            end,
            desc = 'Git stash',
        },
        {
            '<Leader>gd',
            function()
                Snacks.picker.git_diff()
            end,
            desc = 'Git diff (hunks)',
        },
        {
            '<Leader>gf',
            function()
                Snacks.picker.git_log_file()
            end,
            desc = 'Git log file',
        },
        {
            '<Leader>gB',
            function()
                Snacks.gitbrowse()
            end,
            desc = 'Git browse',
            mode = { 'n', 'v' },
        },
        -- GitHub
        {
            '<Leader>gi',
            function()
                require('util.forge').pick('issues')
            end,
            desc = 'Issues (open)',
        },
        {
            '<Leader>gI',
            function()
                require('util.forge').pick('issues', { all = true })
            end,
            desc = 'Issues (all)',
        },
        {
            '<Leader>gp',
            function()
                require('util.forge').pick('prs')
            end,
            desc = 'PRs / MRs (open)',
        },
        {
            '<Leader>gP',
            function()
                require('util.forge').pick('prs', { all = true })
            end,
            desc = 'PRs / MRs (all)',
        },
        -- Grep
        {
            '<Leader>sb',
            function()
                Snacks.picker.lines()
            end,
            desc = 'Buffer lines',
        },
        {
            '<Leader>sB',
            function()
                Snacks.picker.grep_buffers()
            end,
            desc = 'Grep open buffers',
        },
        {
            '<Leader>sg',
            function()
                Snacks.picker.grep()
            end,
            desc = 'Grep',
        },
        {
            '<Leader>sw',
            function()
                Snacks.picker.grep_word()
            end,
            desc = 'Visual selection or word',
            mode = { 'n', 'x' },
        },
        -- Search
        {
            '<Leader>s"',
            function()
                Snacks.picker.registers()
            end,
            desc = 'Registers',
        },
        {
            '<Leader>s/',
            function()
                Snacks.picker.search_history()
            end,
            desc = 'Search history',
        },
        {
            '<Leader>sa',
            function()
                Snacks.picker.autocmds()
            end,
            desc = 'Autocmds',
        },
        {
            '<Leader>sc',
            function()
                Snacks.picker.command_history()
            end,
            desc = 'Command history',
        },
        {
            '<Leader>sC',
            function()
                Snacks.picker.commands()
            end,
            desc = 'Commands',
        },
        {
            '<Leader>sd',
            function()
                Snacks.picker.diagnostics()
            end,
            desc = 'Diagnostics',
        },
        {
            '<Leader>sD',
            function()
                Snacks.picker.diagnostics_buffer()
            end,
            desc = 'Buffer diagnostics',
        },
        {
            '<Leader>sh',
            function()
                Snacks.picker.help()
            end,
            desc = 'Help pages',
        },
        {
            '<Leader>sH',
            function()
                Snacks.picker.highlights()
            end,
            desc = 'Highlights',
        },
        {
            '<Leader>si',
            function()
                Snacks.picker.icons()
            end,
            desc = 'Icons',
        },
        {
            '<Leader>sj',
            function()
                Snacks.picker.jumps()
            end,
            desc = 'Jumps',
        },
        {
            '<Leader>sk',
            function()
                Snacks.picker.keymaps()
            end,
            desc = 'Keymaps',
        },
        {
            '<Leader>sl',
            function()
                Snacks.picker.loclist()
            end,
            desc = 'Location list',
        },
        {
            '<Leader>sm',
            function()
                Snacks.picker.marks()
            end,
            desc = 'Marks',
        },
        {
            '<Leader>sM',
            function()
                Snacks.picker.man()
            end,
            desc = 'Man pages',
        },
        {
            '<Leader>sp',
            function()
                Snacks.picker.lazy()
            end,
            desc = 'Search for plugin spec',
        },
        {
            '<Leader>sq',
            function()
                Snacks.picker.qflist()
            end,
            desc = 'Quickfix list',
        },
        {
            '<Leader>sR',
            function()
                Snacks.picker.resume()
            end,
            desc = 'Resume',
        },
        {
            '<Leader>su',
            function()
                Snacks.picker.undo()
            end,
            desc = 'Undo history',
        },
        -- Zen
        {
            '<Leader>z',
            function()
                Snacks.zen()
            end,
            desc = 'Toggle zen mode',
        },
        {
            '<Leader>Z',
            function()
                Snacks.zen.zoom()
            end,
            desc = 'Toggle zoom',
        },
        -- LSP references (words)
        {
            ']]',
            function()
                Snacks.words.jump(vim.v.count1)
            end,
            desc = 'Next reference',
        },
        {
            '[[',
            function()
                Snacks.words.jump(-vim.v.count1)
            end,
            desc = 'Prev reference',
        },
    },
    init = function()
        vim.api.nvim_create_autocmd('User', {
            pattern = 'VeryLazy',
            callback = function()
                -- Toggle keymaps
                Snacks.toggle.option('spell', { name = 'Spelling' }):map('<Leader>us')
                Snacks.toggle.option('wrap', { name = 'Wrap' }):map('<Leader>uw')
                Snacks.toggle.diagnostics():map('<Leader>ud')
                Snacks.toggle.inlay_hints():map('<Leader>uh')
                Snacks.toggle.indent():map('<Leader>ug')
                Snacks.toggle.dim():map('<Leader>uD')
                Snacks.toggle
                    .new({
                        id = 'harper',
                        name = 'Harper',
                        get = function()
                            return #vim.lsp.get_clients({ bufnr = 0, name = 'harper_ls' }) > 0
                        end,
                        set = function(state)
                            local buf = vim.api.nvim_get_current_buf()
                            if state then
                                -- attach to this buffer, even in a filetype Harper is not enabled for
                                local config = vim.deepcopy(vim.lsp.config.harper_ls)
                                config.root_dir = vim.fs.root(buf, { '.harper-dictionary.txt', '.git' })
                                    or vim.fn.getcwd()
                                vim.lsp.start(config, { bufnr = buf })
                            else
                                for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf, name = 'harper_ls' })) do
                                    vim.lsp.buf_detach_client(buf, client.id)
                                end
                            end
                        end,
                    })
                    :map('<Leader>uH')
                Snacks.toggle
                    .new({
                        id = 'treesitter_context',
                        name = 'Treesitter Context',
                        get = function()
                            return require('treesitter-context').enabled()
                        end,
                        set = function(state)
                            if state then
                                require('treesitter-context').enable()
                            else
                                require('treesitter-context').disable()
                            end
                        end,
                    })
                    :map('<Leader>ut')
            end,
        })
    end,
    ---@module 'snacks'
    ---@type snacks.Config
    opts = {
        bigfile = { enabled = true },
        dashboard = {
            enabled = true,
            preset = {
                -- default keys (from snacks), plus Mason before Quit
                keys = {
                    { icon = ' ', key = 'f', desc = 'Find File', action = ":lua Snacks.dashboard.pick('files')" },
                    { icon = ' ', key = 'n', desc = 'New File', action = ':ene | startinsert' },
                    {
                        icon = ' ',
                        key = 'g',
                        desc = 'Find Text',
                        action = ":lua Snacks.dashboard.pick('live_grep')",
                    },
                    {
                        icon = ' ',
                        key = 'r',
                        desc = 'Recent Files',
                        action = ":lua Snacks.dashboard.pick('oldfiles')",
                    },
                    {
                        icon = ' ',
                        key = 'c',
                        desc = 'Config',
                        action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
                    },
                    {
                        icon = ' ',
                        key = 's',
                        desc = 'Restore Session',
                        -- not `section = 'session'`: that gives no feedback without a session
                        action = function()
                            require('util.session').restore()
                        end,
                    },
                    {
                        icon = '󰒲 ',
                        key = 'L',
                        desc = 'Lazy',
                        action = ':Lazy',
                        enabled = package.loaded.lazy ~= nil,
                    },
                    { icon = ' ', key = 'M', desc = 'Mason', action = ':Mason' },
                    { icon = ' ', key = 'q', desc = 'Quit', action = ':qa' },
                },
            },
            sections = {
                -- the default header, with a left to right gradient (colours in catppuccin.lua)
                function(self)
                    local steps = 0
                    while vim.fn.hlexists('DashboardLogo' .. steps + 1) == 1 do
                        steps = steps + 1
                    end
                    steps = math.max(steps, 1)
                    local lines = vim.split(self.opts.preset.header, '\n')
                    local width = 0
                    for _, line in ipairs(lines) do
                        width = math.max(width, vim.fn.strchars(line))
                    end
                    local text = {}
                    for _, line in ipairs(lines) do
                        for i = 1, steps do
                            local from, to = math.floor((i - 1) * width / steps), math.floor(i * width / steps)
                            text[#text + 1] = { vim.fn.strcharpart(line, from, to - from), hl = 'DashboardLogo' .. i }
                        end
                        text[#text + 1] = { '\n' }
                    end
                    text[#text] = nil -- no newline after the last line
                    return { text = text, align = 'center', padding = 2 }
                end,
                { section = 'keys', gap = 1, padding = 1 },
                {
                    pane = 2,
                    icon = ' ',
                    title = 'Recent Files',
                    section = 'recent_files',
                    indent = 2,
                    padding = 1,
                    filter = function(file)
                        return not is_temporary(file)
                    end,
                },
                {
                    pane = 2,
                    icon = ' ',
                    title = 'Projects',
                    section = 'projects',
                    indent = 2,
                    padding = 1,
                    filter = in_project_roots,
                },
                {
                    pane = 2,
                    icon = ' ',
                    title = 'Git Status',
                    section = 'terminal',
                    enabled = function()
                        return Snacks.git.get_root() ~= nil
                    end,
                    cmd = 'git status --short --branch --renames',
                    height = 5,
                    padding = 1,
                    ttl = 5 * 60,
                    indent = 3,
                },
                -- open issues and PRs/MRs, for repos hosted on GitHub or GitLab
                function()
                    return require('util.dashboard').sections()
                end,
                { section = 'startup' },
            },
        },
        dim = {
            animate = { enabled = false },
        },
        explorer = {
            enabled = true,
            replace_netrw = false, -- oil handles directory buffers
        },
        input = { enabled = true },
        notifier = {
            enabled = true,
            level = vim.log.levels.INFO,
        },
        picker = {
            enabled = true,
            sources = {
                recent = {
                    transform = function(item)
                        return not is_temporary(item.file)
                    end,
                },
                projects = {
                    dev = project_roots, -- also list every repo found under these
                    transform = function(item)
                        return in_project_roots(item.file)
                    end,
                },
            },
            actions = {
                -- resolved on use so trouble stays lazy-loaded
                trouble_open = function(...)
                    return require('trouble.sources.snacks').actions.trouble_open.action(...)
                end,
            },
            win = {
                input = {
                    keys = {
                        ['<C-c>'] = { 'cancel', mode = { 'n', 'i' } },
                        ['<A-t>'] = { 'trouble_open', mode = { 'n', 'i' } },
                    },
                },
                list = {
                    keys = {
                        ['<C-c>'] = 'cancel',
                        ['<A-t>'] = 'trouble_open',
                    },
                },
            },
        },
        indent = {
            enabled = true,
            animate = { enabled = false },
            indent = {
                hl = {
                    'SnacksIndent1',
                    'SnacksIndent2',
                    'SnacksIndent3',
                    'SnacksIndent4',
                    'SnacksIndent5',
                    'SnacksIndent6',
                    'SnacksIndent7',
                    'SnacksIndent8',
                },
            },
            scope = {
                hl = {
                    'SnacksIndentScope1',
                    'SnacksIndentScope2',
                    'SnacksIndentScope3',
                    'SnacksIndentScope4',
                    'SnacksIndentScope5',
                    'SnacksIndentScope6',
                    'SnacksIndentScope7',
                    'SnacksIndentScope8',
                },
            },
        },
        scope = { enabled = true },
        terminal = {
            shell = vim.env.SHELL, -- login shell; vim.o.shell is /bin/sh for commands
        },
        words = { enabled = true },
        statuscolumn = {
            enabled = true,
            folds = {
                open = true,
            },
        },
    },
}
