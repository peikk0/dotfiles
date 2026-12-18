-- Code forges (GitHub, GitLab, ...): finds which one hosts a repository, for the <Leader>g
-- pickers and the dashboard previews.
--
-- Each forge is a module next to this one (see util.forge.Provider). To add one, write its
-- module and add its host to `hosts`.
local M = {}

---@alias util.forge.Kind 'issues'|'prs'

---@class util.forge.Provider
---@field cli string executable it needs
---@field kinds table<util.forge.Kind, { label: string, prefix: string }> prefix: printed before numbers
---@field preview_command fun(kind: util.forge.Kind, repo: string, limit: integer, format: string): string[] command printing the latest items, formatted by the jq program `format`
---@field pick fun(kind: util.forge.Kind, repo: string, opts?: { all?: boolean }) picker of the items, `all` to include closed ones

local hosts = { ['github.com'] = 'github', ['gitlab.com'] = 'gitlab' }

---@param url string git remote URL (SSH or HTTPS)
---@return 'github'|'gitlab'|nil forge
---@return string? repo path of the repository on the forge
local function parse_origin(url)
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
local function origin(dir)
    if not origins[dir] then
        local ok, out = pcall(function()
            return vim.system({ 'git', 'remote', 'get-url', 'origin' }, { cwd = dir, text = true }):wait(1000)
        end)
        local forge, repo
        if ok and out.code == 0 then
            forge, repo = parse_origin(vim.trim(out.stdout or ''))
        end
        origins[dir] = { forge = forge, repo = repo }
    end
    return origins[dir].forge, origins[dir].repo
end

--- The forge of the repository in the current directory
---@return util.forge.Provider?
---@return string? repo
local function current()
    local name, repo = origin(vim.fn.getcwd())
    if not name or not repo then
        return nil
    end
    return require('util.forge.' .. name), repo
end

--- Open the issue or PR/MR picker for the forge of the current directory
---@param kind util.forge.Kind
---@param opts? { all?: boolean } all: include closed and merged
function M.pick(kind, opts)
    local provider, repo = current()
    if not provider or not repo then
        vim.notify('No picker for this forge', vim.log.levels.WARN)
        return
    end
    provider.pick(kind, repo, opts)
end

--- jq program printing one line per issue or PR/MR: number, title, time since the last update.
--- Works on the output of both `gh --json number,title,updatedAt` and the GitLab API.
---@param prefix string printed before the number
local function row_format(prefix)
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

local LIMIT = 5 -- items previewed on the dashboard
local TTL = 5 * 60 -- seconds they are cached for

--- Dashboard sections for the current directory: previews of the open issues and PRs/MRs
---@return table[]
function M.sections()
    local provider, repo = current()
    if not provider or not repo then
        return {}
    end

    local icons = { issues = ' ', prs = ' ' }
    local keys = { issues = 'i', prs = 'p' }

    ---@param kind util.forge.Kind
    local function section(kind)
        local item = provider.kinds[kind]
        return {
            pane = 2,
            section = 'terminal',
            enabled = vim.fn.executable(provider.cli) == 1,
            icon = icons[kind],
            title = 'Open ' .. item.label,
            key = keys[kind],
            action = function()
                provider.pick(kind, repo)
            end,
            cmd = provider.preview_command(kind, repo, LIMIT, row_format(item.prefix)),
            height = LIMIT,
            padding = 1,
            ttl = TTL,
            indent = 3,
        }
    end

    return { section('issues'), section('prs') }
end

return M
