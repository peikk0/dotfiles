-- GitLab provider (see util.forge), using glab, with its own snacks pickers for gitlab.com

-- what the API calls them, and the picker titles
local api = {
    issues = { resource = 'issues', title = 'GitLab issues' },
    prs = { resource = 'merge_requests', title = 'GitLab merge requests' },
}

---@type table<util.forge.Kind, { label: string, prefix: string }>
local kinds = {
    issues = { label = 'Issues', prefix = '#' },
    prs = { label = 'MRs', prefix = '!' },
}

---@param ... string arguments to glab
---@return string[] argv running glab without its update and what's new notices
local function glab(...)
    return { 'env', 'GLAB_CHECK_UPDATE=false', 'GLAB_SHOW_WHATS_NEW=false', 'glab', ... }
end

--- Command listing the issues or merge requests of a project as JSON, most recently updated first
---@param kind 'issues'|'prs'
---@param repo string project path, such as group/project
---@param opts { limit: integer, all?: boolean } all: include closed and merged
---@return string[]
local function list_command(kind, repo, opts)
    local project = repo:gsub('/', '%%2F')
    local query = 'order_by=updated_at&per_page=' .. opts.limit .. (opts.all and '' or '&state=opened')
    local endpoint = ('projects/%s/%s?%s'):format(project, api[kind].resource, query)
    return glab('api', '--hostname', 'gitlab.com', endpoint)
end

-- Runs a command printing JSON, and formats its output with jq: sh -c JQ_SCRIPT sh <program> <command...>
local JQ_SCRIPT = [[
    program=$1
    shift
    "$@" | jq --raw-output "$program"
]]

-- glab's own list output is too wide for the dashboard, so format the API response
local function preview_command(kind, repo, limit, format)
    local list = list_command(kind, repo, { limit = limit })
    return vim.list_extend({ 'sh', '-c', JQ_SCRIPT, 'sh', format }, list)
end

local state_highlights = { opened = 'DiagnosticOk', merged = 'Special', closed = 'DiagnosticError' }

---@param timestamp string such as 2026-12-17T01:23:45.678Z
---@return integer seconds since the epoch, if the timestamp was in local time
local function parse_local_time(timestamp)
    return vim.fn.strptime('%Y-%m-%dT%H:%M:%S', timestamp:sub(1, 19))
end

--- To add to a UTC timestamp parsed as local time.
--- Can be an hour off across a DST change, which is fine for a relative time.
---@return integer
local function utc_offset()
    local now = os.time()
    return now - parse_local_time(os.date('!%Y-%m-%dT%H:%M:%S', now) --[[@as string]])
end

---@param data table an issue or merge request from the GitLab API
---@param prefix string
---@param offset integer see utc_offset()
local function to_item(data, prefix, offset)
    local author = data.author and data.author.username or ''
    local ago = Snacks.picker.util.reltime(parse_local_time(data.updated_at) + offset)
    local preview = {
        '# ' .. data.title,
        '',
        ('%s%d · %s · @%s · updated %s'):format(prefix, data.iid, data.state, author, ago),
    }
    if data.source_branch then
        preview[#preview + 1] = ('`%s` → `%s`'):format(data.source_branch, data.target_branch)
    end
    if data.labels and #data.labels > 0 then
        preview[#preview + 1] = 'Labels: ' .. table.concat(data.labels, ', ')
    end
    vim.list_extend(preview, { '', '---', '', ((data.description or ''):gsub('\r', '')) })
    return {
        text = ('%s%d %s @%s'):format(prefix, data.iid, data.title, author),
        number = data.iid,
        ref = prefix .. data.iid,
        title = data.title,
        state = data.state,
        author = author,
        ago = ago,
        url = data.web_url,
        preview = { text = table.concat(preview, '\n'), ft = 'markdown' },
    }
end

---@param number integer
---@param dir string
local function checkout(number, dir)
    local question = ('Check out !%d? This switches the branch of %s'):format(number, vim.fn.fnamemodify(dir, ':~'))
    if vim.fn.confirm(question, '&Yes\n&No', 2) ~= 1 then
        return
    end
    vim.system(
        glab('mr', 'checkout', tostring(number)),
        { cwd = dir, text = true },
        vim.schedule_wrap(function(out)
            if out.code == 0 then
                vim.notify(('Checked out !%d'):format(number))
                vim.cmd.checktime()
            else
                vim.notify(vim.trim(out.stderr or 'glab mr checkout failed'), vim.log.levels.ERROR)
            end
        end)
    )
end

---@param kind 'issues'|'prs'
---@param items table[]
---@param dir string
local function show(kind, items, dir)
    local keys = { ['<C-y>'] = { 'copy_url', mode = { 'n', 'i' } } }
    if kind == 'prs' then
        keys['<C-o>'] = { 'checkout', mode = { 'n', 'i' } }
    end
    Snacks.picker.pick({
        source = 'gitlab_' .. kind,
        title = api[kind].title,
        items = items,
        preview = 'preview',
        format = function(item)
            return {
                { ('%-7s'):format(item.ref), state_highlights[item.state] or 'Normal' },
                { item.title },
                { '  @' .. item.author, 'Function' },
                { '  ' .. item.ago, 'Comment' },
            }
        end,
        confirm = function(picker, item)
            picker:close()
            if item then
                vim.ui.open(item.url)
            end
        end,
        actions = {
            copy_url = function(_, item)
                if item then
                    vim.fn.setreg('+', item.url)
                    vim.notify('Copied ' .. item.url)
                end
            end,
            checkout = function(picker, item)
                picker:close()
                if item then
                    vim.schedule(function()
                        checkout(item.number, dir)
                    end)
                end
            end,
        },
        win = { input = { keys = keys }, list = { keys = keys } },
    })
end

---@param kind 'issues'|'prs'
---@param repo string project path, such as group/project
---@param opts? { all?: boolean } all: include closed and merged
local function pick(kind, repo, opts)
    if vim.fn.executable('glab') ~= 1 then
        vim.notify('glab is not installed', vim.log.levels.ERROR)
        return
    end
    local dir = vim.fn.getcwd()
    local ok, err = pcall(
        vim.system,
        list_command(kind, repo, { limit = 100, all = opts and opts.all }),
        { text = true },
        vim.schedule_wrap(function(out)
            local decoded, data = pcall(vim.json.decode, out.stdout or '', { luanil = { object = true } })
            if out.code ~= 0 or not decoded or not vim.islist(data) then
                local message = vim.trim(out.stderr or '')
                vim.notify(message ~= '' and message or 'glab api failed', vim.log.levels.ERROR)
                return
            end
            if #data == 0 then
                vim.notify(('No %s found in %s'):format(api[kind].title, repo))
                return
            end
            local offset = utc_offset()
            local items = vim.tbl_map(function(entry)
                return to_item(entry, kinds[kind].prefix, offset)
            end, data)
            show(kind, items, dir)
        end)
    )
    if not ok then
        vim.notify('Could not run glab: ' .. tostring(err), vim.log.levels.ERROR)
    end
end

---@type util.forge.Provider
return {
    cli = 'glab',
    kinds = kinds,
    preview_command = preview_command,
    pick = pick,
}
