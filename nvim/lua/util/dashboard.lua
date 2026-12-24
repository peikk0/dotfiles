-- The start screen: configuration of the snacks dashboard
local paths = require('util.paths')

--- The default header, with a left to right gradient (colours in plugins/catppuccin.lua)
local function header(self)
    local steps = 0
    while vim.fn.hlexists('MyDashboardLogo' .. steps + 1) == 1 do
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
            text[#text + 1] = { vim.fn.strcharpart(line, from, to - from), hl = 'MyDashboardLogo' .. i }
        end
        text[#text + 1] = { '\n' }
    end
    text[#text] = nil -- no newline after the last line
    return { text = text, align = 'center', padding = 2 }
end

---@type snacks.dashboard.Config|{}
return {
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
        header,
        { section = 'keys', gap = 1, padding = 1 },
        {
            pane = 2,
            icon = ' ',
            title = 'Recent Files',
            section = 'recent_files',
            indent = 2,
            padding = 1,
            filter = function(file)
                return not paths.is_temporary(file)
            end,
        },
        {
            pane = 2,
            icon = ' ',
            title = 'Projects',
            section = 'projects',
            indent = 2,
            padding = 1,
            filter = paths.in_project_roots,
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
            return require('util.forge').sections()
        end,
        { section = 'startup' },
    },
}
