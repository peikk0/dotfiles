-- Dashboard sections previewing the open issues and PRs/MRs of the repo, when its origin is on GitHub or GitLab
local M = {}

local LIMIT = 5
local TTL = 5 * 60 -- seconds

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

-- Runs a command printing JSON, and formats its output with jq: sh -c JQ_SCRIPT sh <program> <command...>
local JQ_SCRIPT = [[
    program=$1
    shift
    "$@" | jq --raw-output "$program"
]]

---@alias util.dashboard.Kind 'issues'|'prs'

---@class util.dashboard.Forge
---@field cli string executable needed to list issues and PRs
---@field titles table<util.dashboard.Kind, string>
---@field prefixes table<util.dashboard.Kind, string> printed before the numbers
---@field cmd fun(kind: util.dashboard.Kind, repo: string, format: string): string[] command printing the preview
---@field open fun(kind: util.dashboard.Kind, repo: string) open the full list

local gitlab_kinds = require('util.gitlab').kinds

---@type table<string, util.dashboard.Forge>
local forges = {
    github = {
        cli = 'gh',
        titles = { issues = 'Open Issues', prs = 'Open PRs' },
        prefixes = { issues = '#', prs = '#' },
        cmd = function(kind, repo, format)
            local subcommands = { issues = 'issue', prs = 'pr' }
            return command(
                { GH_PAGER = 'cat' },
                { 'gh', subcommands[kind], 'list' },
                { '--repo', repo },
                { '--limit', tostring(LIMIT) },
                { '--search', 'sort:updated-desc' },
                { '--json', 'number,title,updatedAt' },
                { '--jq', format }
            )
        end,
        open = function(kind, repo)
            local pickers = { issues = Snacks.picker.gh_issue, prs = Snacks.picker.gh_pr }
            pickers[kind]({ repo = repo })
        end,
    },
    gitlab = {
        cli = 'glab',
        titles = { issues = 'Open ' .. gitlab_kinds.issues.label, prs = 'Open ' .. gitlab_kinds.prs.label },
        prefixes = { issues = gitlab_kinds.issues.prefix, prs = gitlab_kinds.prs.prefix },
        cmd = function(kind, repo, format)
            -- glab's own list output is too wide for the dashboard, so format the API response
            local list = require('util.gitlab').list_command(kind, repo, { limit = LIMIT })
            return vim.list_extend({ 'sh', '-c', JQ_SCRIPT, 'sh', format }, list)
        end,
        open = function(kind, repo)
            require('util.gitlab').pick(kind, repo)
        end,
    },
}

local icons = { issues = ' ', prs = ' ' }
local keys = { issues = 'i', prs = 'p' }

--- Dashboard sections for the current directory: previews of the open issues and PRs/MRs
---@return table[]
function M.sections()
    local name, repo = require('util.forge').origin(vim.fn.getcwd())
    local forge = forges[name]
    if not forge or not repo then
        return {}
    end

    ---@param kind util.dashboard.Kind
    local function section(kind)
        return {
            pane = 2,
            section = 'terminal',
            enabled = vim.fn.executable(forge.cli) == 1,
            icon = icons[kind],
            title = forge.titles[kind],
            key = keys[kind],
            action = function()
                forge.open(kind, repo)
            end,
            cmd = forge.cmd(kind, repo, row_format(forge.prefixes[kind])),
            height = LIMIT,
            padding = 1,
            ttl = TTL,
            indent = 3,
        }
    end

    return { section('issues'), section('prs') }
end

return M
