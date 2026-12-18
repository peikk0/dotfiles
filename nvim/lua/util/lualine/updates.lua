-- Pending lazy.nvim and mason updates, counted for util.lualine.statusline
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

--- Counted by lazy.nvim's update checker
---@return integer
function M.lazy()
    return #require('lazy.manage.checker').updated
end

return M
