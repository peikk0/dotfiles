-- Pending treesitter parser, lazy.nvim and mise updates, counted for util.lualine.statusline
local M = {}

local mise_count = 0
local mise_checked = false

-- from the home directory, so that only the global tools count, not those of a project
local function count_mise()
    mise_checked = true
    vim.system(
        { 'mise', 'outdated', '--json' },
        { cwd = vim.env.HOME, text = true },
        vim.schedule_wrap(function(out)
            if out.code ~= 0 then
                vim.notify(vim.trim(out.stderr), vim.log.levels.WARN, { title = 'mise outdated' })
                return
            end
            mise_count = vim.tbl_count(vim.json.decode(out.stdout))
        end)
    )
end

--- Outdated global mise tools, checked once, and again after M.upgrade_mise()
---@return integer
function M.mise()
    if not mise_checked then
        count_mise()
    end
    return mise_count
end

--- Upgrade the global mise tools in a terminal, left open to show the result
function M.upgrade_mise()
    local terminal = Snacks.terminal.open({ 'mise', 'upgrade' }, { cwd = vim.env.HOME, auto_close = false })
    terminal:on('TermClose', count_mise, { buf = true })
end

local parsers_count = 0
local parsers_stale = true -- the count is out of date
local parsers_watched = false

---@return integer
local function count_parsers()
    local expected = require('nvim-treesitter.parsers')
    local dir = require('nvim-treesitter.config').get_install_dir('parser-info')
    local count = 0
    for file in vim.fs.dir(dir) do
        local lang = file:match('^(.+)%.revision$')
        local revision = lang and expected[lang] and expected[lang].install_info.revision
        if revision and vim.trim(vim.fn.readfile(vim.fs.joinpath(dir, file), '', 1)[1] or '') ~= revision then
            count = count + 1
        end
    end
    return count
end

--- Installed parsers older than the revision nvim-treesitter expects, as after updating the plugin
---@return integer
function M.parsers()
    if not parsers_watched then
        parsers_watched = true
        require('util.treesitter').on_parsers_change(function()
            parsers_stale = true
        end)
    end
    if parsers_stale then
        parsers_stale = false
        parsers_count = count_parsers()
    end
    return parsers_count
end

--- Counted by lazy.nvim's update checker
---@return integer
function M.lazy()
    return #require('lazy.manage.checker').updated
end

return M
