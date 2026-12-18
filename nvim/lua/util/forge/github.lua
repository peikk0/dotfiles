-- GitHub provider (see util.forge), using gh. The pickers are the ones from snacks
---@type util.forge.Provider
local M = {
    cli = 'gh',
    kinds = {
        issues = { label = 'Issues', prefix = '#' },
        prs = { label = 'PRs', prefix = '#' },
    },
    preview_command = function(kind, repo, limit, format)
        local subcommands = { issues = 'issue', prs = 'pr' }
        local words = {
            { 'env', 'GH_PAGER=cat', 'gh', subcommands[kind], 'list' },
            { '--repo', repo },
            { '--limit', tostring(limit) },
            { '--search', 'sort:updated-desc' },
            { '--json', 'number,title,updatedAt' },
            { '--jq', format },
        }
        return vim.iter(words):flatten():totable() ---@diagnostic disable-line: undefined-field
    end,
    pick = function(kind, repo, opts)
        local pickers = { issues = Snacks.picker.gh_issue, prs = Snacks.picker.gh_pr }
        local filter = { repo = repo }
        if opts and opts.all then
            filter.state = 'all'
        end
        pickers[kind](filter)
    end,
}

return M
