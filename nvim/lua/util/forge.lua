-- The code forge (GitHub, GitLab, ...) a repository is hosted on
local M = {}

local hosts = { ['github.com'] = 'github', ['gitlab.com'] = 'gitlab' }

---@param url string git remote URL (SSH or HTTPS)
---@return 'github'|'gitlab'|nil forge
---@return string? repo path of the repository on the forge
function M.parse_origin(url)
    local host, path
    if url:find('://', 1, true) then
        host, path = url:match('^%a[%w+.-]*://([^/]+)/(.+)$')
        host = host and host:gsub('^.*@', ''):gsub(':%d+$', '')
    else
        host, path = url:match('^[^@/]+@([^:/]+):(.+)$')
    end
    local forge = hosts[host]
    if not forge or not path then
        return nil
    end
    path = path:gsub('^/', ''):gsub('/$', ''):gsub('%.git$', '')
    return forge, path
end

local origins = {} ---@type table<string, { forge?: 'github'|'gitlab', repo?: string }> by directory

---@param dir string
---@return 'github'|'gitlab'|nil forge
---@return string? repo
function M.origin(dir)
    if not origins[dir] then
        local ok, out = pcall(function()
            return vim.system({ 'git', 'remote', 'get-url', 'origin' }, { cwd = dir, text = true }):wait(1000)
        end)
        local forge, repo
        if ok and out.code == 0 then
            forge, repo = M.parse_origin(vim.trim(out.stdout or ''))
        end
        origins[dir] = { forge = forge, repo = repo }
    end
    return origins[dir].forge, origins[dir].repo
end

--- Open the issue or PR/MR picker for the forge of the current directory
---@param kind 'issues'|'prs'
---@param opts? { all?: boolean } all: include closed and merged
function M.pick(kind, opts)
    opts = opts or {}
    local forge, repo = M.origin(vim.fn.getcwd())
    if forge == 'github' then
        local pickers = { issues = Snacks.picker.gh_issue, prs = Snacks.picker.gh_pr }
        pickers[kind]({ repo = repo, state = opts.all and 'all' or nil })
    elseif forge == 'gitlab' and repo then
        require('util.gitlab').pick(kind, repo, opts)
    else
        vim.notify('No picker for this forge', vim.log.levels.WARN)
    end
end

return M
