-- Dashboard sections previewing the open issues and PRs/MRs of the repo, when its origin is on GitHub or GitLab
local M = {}

local LIMIT = 5
local TTL = 5 * 60 -- seconds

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

--- jq program printing one line per issue or PR/MR: number, title, time since the last update.
--- Works on the output of both `gh --json number,title,updatedAt` and the GitLab API.
---@param prefix string printed before the number
function M.row_format(prefix)
    local program = [==[
def ago:
  (now - (sub("\\.[0-9]+"; "") | fromdateiso8601)) as $s
  | [[31536000, "year"], [2592000, "month"], [86400, "day"], [3600, "hour"], [60, "minute"]]
  | map(select($s >= .[0]))
  | if length == 0 then "just now"
    else .[0] as [$d, $unit] | ($s / $d | floor) as $n
      | "\($n) \($unit)\(if $n == 1 then "" else "s" end) ago"
    end;
def pad($w): . + ((" " * ([$w - length, 0] | max)) // "");
def fit($w): if length > $w then .[:$w - 1] + "…" else pad($w) end;
.[]
| "\u001b[32m\("@PREFIX@\(.number // .iid)" | pad(6))\u001b[0m \(.title | fit(34)) \u001b[90m\(.updatedAt // .updated_at | ago)\u001b[0m"
]==]
    return (program:gsub('@PREFIX@', prefix))
end

local origins = {} ---@type table<string, { forge?: 'github'|'gitlab', repo?: string }> by directory

---@param dir string
local function origin(dir)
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

--- Build an argv from environment variables, a command and its flags
---@param env table<string, string>
---@param ... string[] words, or a flag with its value
---@return string[]
local function command(env, ...)
    local argv = { 'env' }
    for name, value in vim.spairs(env) do
        argv[#argv + 1] = name .. '=' .. value
    end
    return vim.list_extend(argv, vim.iter({ ... }):flatten():totable())
end

-- glab's own list output is too wide for the dashboard, so format the API response with jq
local GLAB_SCRIPT = [[
    glab api --hostname gitlab.com "$1" | jq --raw-output "$2"
]]

---@class util.dashboard.Forge
---@field cli string executable needed to list issues and PRs
---@field pr_title string
---@field pr_prefix string printed before PR numbers
---@field cmd fun(repo: string, prs: boolean, format: string): string[] command printing the preview
---@field open fun(repo: string, prs: boolean) open the full list

---@type table<string, util.dashboard.Forge>
local forges = {
    github = {
        cli = 'gh',
        pr_title = 'Open PRs',
        pr_prefix = '#',
        cmd = function(repo, prs, format)
            return command(
                { GH_PAGER = 'cat' },
                { 'gh', prs and 'pr' or 'issue', 'list' },
                { '--repo', repo },
                { '--limit', tostring(LIMIT) },
                { '--search', 'sort:updated-desc' },
                { '--json', 'number,title,updatedAt' },
                { '--jq', format }
            )
        end,
        open = function(repo, prs)
            if prs then
                Snacks.picker.gh_pr({ repo = repo })
            else
                Snacks.picker.gh_issue({ repo = repo })
            end
        end,
    },
    gitlab = {
        cli = 'glab',
        pr_title = 'Open MRs',
        pr_prefix = '!',
        cmd = function(repo, prs, format)
            local project = repo:gsub('/', '%%2F')
            local resource = prs and 'merge_requests' or 'issues'
            local query = 'state=opened&order_by=updated_at&per_page=' .. LIMIT
            local endpoint = ('projects/%s/%s?%s'):format(project, resource, query)

            return command(
                { GLAB_CHECK_UPDATE = 'false', GLAB_SHOW_WHATS_NEW = 'false' },
                { 'sh', '-c', GLAB_SCRIPT, 'sh' },
                { endpoint, format }
            )
        end,
        open = function(repo, prs)
            vim.ui.open(('https://gitlab.com/%s/-/%s'):format(repo, prs and 'merge_requests' or 'issues'))
        end,
    },
}

--- Dashboard sections for the current directory: previews of the open issues and PRs/MRs
---@return table[]
function M.sections()
    local name, repo = origin(vim.fn.getcwd())
    local forge = forges[name]
    if not forge or not repo then
        return {}
    end

    ---@param prs boolean
    local function section(prs)
        return {
            pane = 2,
            section = 'terminal',
            enabled = vim.fn.executable(forge.cli) == 1,
            icon = prs and ' ' or ' ',
            title = prs and forge.pr_title or 'Open Issues',
            key = prs and 'p' or 'i',
            action = function()
                forge.open(repo, prs)
            end,
            cmd = forge.cmd(repo, prs, M.row_format(prs and forge.pr_prefix or '#')),
            height = LIMIT,
            padding = 1,
            ttl = TTL,
            indent = 3,
        }
    end

    return { section(false), section(true) }
end

return M
