-- Autocommands

local norelnumins = vim.api.nvim_create_augroup('no_relative_number_in_insert_mode', { clear = true })
vim.api.nvim_create_autocmd({ 'InsertEnter' }, {
    pattern = '*',
    group = norelnumins,
    command = 'set norelativenumber',
})
vim.api.nvim_create_autocmd({ 'InsertLeave' }, {
    pattern = '*',
    group = norelnumins,
    command = 'set relativenumber',
})

local filetype_settings = vim.api.nvim_create_augroup('filetype_settings', { clear = false })
vim.api.nvim_create_autocmd({ 'FileType' }, {
    pattern = 'go',
    group = filetype_settings,
    command = 'setlocal shiftwidth=8 tabstop=8 noexpandtab',
})
vim.api.nvim_create_autocmd({ 'FileType' }, {
    pattern = 'helm',
    group = filetype_settings,
    command = 'setlocal shiftwidth=2 tabstop=2',
})
vim.api.nvim_create_autocmd({ 'FileType' }, {
    pattern = 'json',
    group = filetype_settings,
    command = 'setlocal foldmethod=syntax',
})
vim.api.nvim_create_autocmd({ 'FileType' }, {
    pattern = 'jsonnet',
    group = filetype_settings,
    command = 'setlocal shiftwidth=2 tabstop=2',
})
vim.api.nvim_create_autocmd({ 'FileType' }, {
    pattern = 'python',
    group = filetype_settings,
    command = 'setlocal shiftwidth=4 tabstop=4',
})
vim.api.nvim_create_autocmd({ 'FileType' }, {
    pattern = 'ruby',
    group = filetype_settings,
    command = 'setlocal shiftwidth=2 tabstop=2',
})
vim.api.nvim_create_autocmd({ 'FileType' }, {
    pattern = 'text',
    group = filetype_settings,
    command = 'setlocal textwidth=120',
})
vim.api.nvim_create_autocmd({ 'FileType' }, {
    pattern = 'yaml',
    group = filetype_settings,
    command = 'setlocal shiftwidth=2 tabstop=2',
})

local lsp = vim.api.nvim_create_augroup('lsp', { clear = false })
vim.api.nvim_create_autocmd({ 'LspAttach' }, {
    group = lsp,
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)

        local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, silent = true, desc = desc })
        end
        if client and client.name == 'rust-analyzer' then
            map('n', 'K', function()
                vim.cmd.RustLsp({ 'hover', 'actions' })
            end, 'Rust hover actions')
        end
        map({ 'n', 'x' }, '<Leader>a', function()
            require('tiny-code-action').code_action()
        end, 'LSP code action')
        map('n', 'gd', function()
            Snacks.picker.lsp_definitions()
        end, 'LSP definition')
        map('n', 'gD', function()
            Snacks.picker.lsp_declarations()
        end, 'LSP declaration')
        map('n', 'grr', function()
            Snacks.picker.lsp_references()
        end, 'LSP references')
        map('n', 'gI', function()
            Snacks.picker.lsp_implementations()
        end, 'LSP implementation')
        map('n', 'gy', function()
            Snacks.picker.lsp_type_definitions()
        end, 'LSP type definition')
        map('n', 'gai', function()
            Snacks.picker.lsp_incoming_calls()
        end, 'LSP incoming calls')
        map('n', 'gao', function()
            Snacks.picker.lsp_outgoing_calls()
        end, 'LSP outgoing calls')
        map('n', '<Leader>ss', function()
            Snacks.picker.lsp_symbols()
        end, 'LSP symbols')
        map('n', '<Leader>sS', function()
            Snacks.picker.lsp_workspace_symbols()
        end, 'LSP workspace symbols')

        -- Enable inlay hints by default, disable in insert mode
        if client and client:supports_method('textDocument/inlayHint') then
            vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })

            local inlay_hints_group = vim.api.nvim_create_augroup('toggle_inlay_hints', { clear = false })

            vim.api.nvim_create_autocmd('InsertEnter', {
                group = inlay_hints_group,
                desc = 'Disable inlay hints',
                buffer = args.buf,
                callback = function()
                    -- remember the state so a manual toggle (<Leader>uh) survives insert mode
                    vim.b[args.buf].inlay_hints_before_insert = vim.lsp.inlay_hint.is_enabled({ bufnr = args.buf })
                    vim.lsp.inlay_hint.enable(false, { bufnr = args.buf })
                end,
            })

            vim.api.nvim_create_autocmd('InsertLeave', {
                group = inlay_hints_group,
                desc = 'Enable inlay hints',
                buffer = args.buf,
                callback = function()
                    if vim.b[args.buf].inlay_hints_before_insert then
                        vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
                    end
                end,
            })
        end
    end,
})

-- Start at the git root so sessions, pickers and :pwd are per repository
vim.api.nvim_create_autocmd('VimEnter', {
    group = vim.api.nvim_create_augroup('cd_git_root', { clear = true }),
    desc = 'chdir to the git root of the starting directory',
    callback = function()
        local root = Snacks.git.get_root(vim.fn.getcwd())
        if root and root ~= vim.fn.getcwd() then
            vim.fn.chdir(root)
        end
    end,
})

-- LSP progress notifications (snacks notifier)
-- https://github.com/folke/snacks.nvim/blob/main/docs/notifier.md
---@type table<number, {token:lsp.ProgressToken, msg:string, done:boolean}[]>
local lsp_progress = vim.defaulttable()
vim.api.nvim_create_autocmd('LspProgress', {
    group = vim.api.nvim_create_augroup('lsp_progress', { clear = true }),
    desc = 'Show LSP progress as notifications',
    ---@param ev {data: {client_id: integer, params: lsp.ProgressParams}}
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        local value = ev.data.params.value --[[@as {percentage?: number, title?: string, message?: string, kind: "begin" | "report" | "end"}]]
        if not client or type(value) ~= 'table' then
            return
        end
        local p = lsp_progress[client.id]

        for i = 1, #p + 1 do
            if i == #p + 1 or p[i].token == ev.data.params.token then
                p[i] = {
                    token = ev.data.params.token,
                    msg = ('[%3d%%] %s%s'):format(
                        value.kind == 'end' and 100 or value.percentage or 100,
                        value.title or '',
                        value.message and (' **%s**'):format(value.message) or ''
                    ),
                    done = value.kind == 'end',
                }
                break
            end
        end

        local msg = {} ---@type string[]
        lsp_progress[client.id] = vim.tbl_filter(function(v)
            return table.insert(msg, v.msg) or not v.done
        end, p)

        local spinner = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }
        vim.notify(table.concat(msg, '\n'), vim.log.levels.INFO, {
            id = 'lsp_progress',
            title = client.name,
            opts = function(notif)
                notif.icon = #lsp_progress[client.id] == 0 and ' '
                    or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
            end,
        })
    end,
})

-- Use Trouble instead of the quickfix and location list windows
local trouble = vim.api.nvim_create_augroup('trouble_qf', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
    group = trouble,
    pattern = 'qf',
    desc = 'Replace quickfix/location list window with Trouble',
    callback = function()
        local is_loclist = vim.fn.getwininfo(vim.fn.win_getid())[1].loclist == 1
        vim.schedule(function()
            if is_loclist then
                vim.cmd.lclose()
                vim.cmd('Trouble loclist open')
            else
                vim.cmd.cclose()
                vim.cmd('Trouble qflist open')
            end
        end)
    end,
})
