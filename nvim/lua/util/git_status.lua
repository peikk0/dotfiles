-- Git status of the whole repository, for the statusline. Counted like the starship prompt does:
-- a file can be in several counts, e.g. staged and modified again
local M = {}

local MAX_AGE = 10000 -- ms, for changes made outside of nvim

---@class util.git_status.Status
---@field conflicted integer
---@field stashed integer
---@field deleted integer
---@field renamed integer
---@field modified integer in the worktree
---@field staged integer added or modified in the index
---@field untracked integer
---@field ahead integer commits, as of the last fetch
---@field behind integer
---@field state? string operation in progress, such as "REBASING 3/7"

---@type table<string, { status?: util.git_status.Status, time: integer, running?: boolean, stale?: boolean }>
local cache = {} -- by repository root

---@param output string of `git status --porcelain=v2 --branch --show-stash`
---@return util.git_status.Status
local function parse(output)
    local status = { conflicted = 0, stashed = 0, deleted = 0, renamed = 0 }
    status.modified, status.staged, status.untracked, status.ahead, status.behind = 0, 0, 0, 0, 0
    local function count(key)
        status[key] = status[key] + 1
    end
    for line in output:gmatch('[^\n]+') do
        local kind, xy = line:match('^(%S) (%S+)')
        local ahead, behind = line:match('^# branch%.ab %+(%d+) %-(%d+)')
        local stashed = line:match('^# stash (%d+)')
        if ahead then
            status.ahead, status.behind = tonumber(ahead), tonumber(behind)
        elseif stashed then
            status.stashed = tonumber(stashed)
        elseif kind == 'u' then
            count('conflicted')
        elseif kind == '?' then
            count('untracked')
        elseif kind == '1' or kind == '2' then
            local index, worktree = xy:sub(1, 1), xy:sub(2, 2)
            if kind == '2' then
                count('renamed')
            end
            if index == 'D' or worktree == 'D' then
                count('deleted')
            end
            if worktree == 'M' or worktree == 'A' then
                count('modified')
            end
            if index == 'M' or index == 'A' or index == 'T' then
                count('staged')
            end
        end
    end
    return status
end

---@param path string
---@return string? first line of the file
local function first_line(path)
    local file = io.open(path, 'r')
    if not file then
        return nil
    end
    local line = file:read('*l')
    file:close()
    return line
end

--- The operation in progress, worded like the starship prompt
---@param root string
---@return string?
local function operation(root)
    local dir = root .. '/.git'
    -- in worktrees and submodules, .git is a file naming the git directory
    if (vim.uv.fs_stat(dir) or {}).type == 'file' then
        local target = (first_line(dir) or ''):match('^gitdir: (.+)$')
        if target then
            dir = target:sub(1, 1) == '/' and target or root .. '/' .. target
        end
    end
    local function exists(name)
        return vim.uv.fs_stat(dir .. '/' .. name) ~= nil
    end
    local function progress(label, current, total)
        current, total = first_line(dir .. '/' .. current), first_line(dir .. '/' .. total)
        return current and total and ('%s %s/%s'):format(label, current, total) or label
    end

    if exists('rebase-merge') then
        return progress('REBASING', 'rebase-merge/msgnum', 'rebase-merge/end')
    elseif exists('rebase-apply') then
        local label = exists('rebase-apply/applying') and 'AM' or 'REBASING'
        return progress(label, 'rebase-apply/next', 'rebase-apply/last')
    elseif exists('MERGE_HEAD') then
        return 'MERGING'
    elseif exists('CHERRY_PICK_HEAD') then
        return 'CHERRY-PICKING'
    elseif exists('REVERT_HEAD') then
        return 'REVERTING'
    elseif exists('BISECT_LOG') then
        return 'BISECTING'
    end
end

---@param root string
local function refresh(root)
    local entry = cache[root]
    entry.running, entry.stale = true, false
    vim.system(
        { 'git', '--no-optional-locks', 'status', '--porcelain=v2', '--branch', '--show-stash' },
        { cwd = root, text = true },
        vim.schedule_wrap(function(out)
            entry.running = false
            entry.time = vim.uv.now()
            entry.status = out.code == 0 and parse(out.stdout) or nil
            if entry.status then
                entry.status.state = operation(root)
            end
        end)
    )
end

local roots = {} ---@type table<string, string> repository root by directory

--- Status of the repository of the current directory. Never blocks: returns the last known
--- status, and updates it in the background when it is out of date.
---@return util.git_status.Status?
function M.get()
    local cwd = vim.fn.getcwd()
    local root = roots[cwd] or Snacks.git.get_root(cwd)
    roots[cwd] = root
    if not root then
        return nil
    end
    cache[root] = cache[root] or { time = 0, stale = true }
    local entry = cache[root]
    if not entry.running and (entry.stale or vim.uv.now() - entry.time > MAX_AGE) then
        refresh(root)
    end
    return entry.status
end

local function invalidate()
    for _, entry in pairs(cache) do
        entry.stale = true
    end
end

local group = vim.api.nvim_create_augroup('git_status', { clear = true })
vim.api.nvim_create_autocmd({ 'BufWritePost', 'FileChangedShellPost', 'FocusGained', 'ShellCmdPost', 'TermLeave' }, {
    group = group,
    callback = invalidate,
})
vim.api.nvim_create_autocmd('User', {
    group = group,
    pattern = { 'GitSignsChanged', 'NeogitStatusRefreshed', 'FugitiveChanged' },
    callback = invalidate,
})

return M
