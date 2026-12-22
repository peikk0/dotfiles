-- Pending treesitter parser, lazy.nvim and mason updates, counted for util.lualine.statusline
local M = {}

local mason_count = 0

local function count_mason()
    local count = 0
    for _, pkg in ipairs(require('mason-registry').get_installed_packages()) do
        local ok, latest = pcall(pkg.get_latest_version, pkg)
        if ok and latest ~= pkg:get_installed_version() and pkg:is_installable({ version = latest }) then
            count = count + 1
        end
    end
    mason_count = count
end

local watching = false

--- Count outdated mason packages now, and again whenever the registry or the installed packages change
local function watch_mason()
    watching = true
    local registry = require('mason-registry')
    local recount = vim.schedule_wrap(count_mason)
    registry:on('update:success', recount)
    registry:on('package:install:success', recount)
    registry:on('package:uninstall:success', recount)
    -- only downloads the registry when the local copy is older than a day
    registry.refresh(recount)
end

---@return integer
function M.mason()
    if not watching then
        watch_mason()
    end
    return mason_count
end

local parsers_count = 0
local parsers_stale = true -- the count is out of date
local parsers_watcher ---@type uv.uv_fs_event_t?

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

--- Count again on the next call after any :TS command or plugin update. The User TSUpdate event
--- fires when they start, and they write a parser's revision file when it is installed.
local function watch_parsers()
    local function invalidate()
        parsers_stale = true
    end
    vim.api.nvim_create_autocmd('User', {
        group = vim.api.nvim_create_augroup('updates_parsers', { clear = true }),
        pattern = 'TSUpdate',
        callback = invalidate,
    })
    parsers_watcher = assert(vim.uv.new_fs_event())
    parsers_watcher:start(
        require('nvim-treesitter.config').get_install_dir('parser-info'),
        {},
        vim.schedule_wrap(invalidate)
    )
end

--- Installed parsers older than the revision nvim-treesitter expects, as after updating the plugin
---@return integer
function M.parsers()
    if not parsers_watcher then
        watch_parsers()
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
