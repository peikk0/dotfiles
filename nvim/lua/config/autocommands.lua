-- Autocommands

local norelnumins = vim.api.nvim_create_augroup('no_relative_number_in_insert_mode', { clear = true })
vim.api.nvim_create_autocmd({ 'InsertEnter' }, {
    pattern = '*',
    group = norelnumins,
    callback = function()
        -- only touch windows that use relative numbers, and remember it for InsertLeave
        if vim.wo.relativenumber then
            vim.wo.relativenumber = false
            vim.w.relnum_in_insert = true
        end
    end,
})
vim.api.nvim_create_autocmd({ 'InsertLeave' }, {
    pattern = '*',
    group = norelnumins,
    callback = function()
        if vim.w.relnum_in_insert then
            vim.wo.relativenumber = true
            vim.w.relnum_in_insert = nil
        end
    end,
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
            local function rust(lhs, cmd, desc, bang)
                map('n', lhs, function()
                    vim.cmd.RustLsp({ args = cmd, bang = bang })
                end, desc)
            end
            rust('K', { 'hover', 'actions' }, 'Rust hover actions')
            rust('<Leader>rd', { 'renderDiagnostic', 'current' }, 'Rust render diagnostic')
            rust('<Leader>re', { 'explainError', 'current' }, 'Rust explain error')
            rust('<Leader>rD', { 'relatedDiagnostics' }, 'Rust related diagnostics')
            rust('<Leader>rm', { 'expandMacro' }, 'Rust expand macro')
            rust('<Leader>rr', { 'runnables' }, 'Rust runnables')
            rust('<Leader>rt', { 'testables' }, 'Rust testables')
            rust('<Leader>rT', { 'testables' }, 'Rust rerun last testable', true)
            rust('<Leader>ro', { 'openDocs' }, 'Rust open docs.rs')
            rust('<Leader>rp', { 'parentModule' }, 'Rust parent module')
            rust('<Leader>rc', { 'openCargo' }, 'Rust open Cargo.toml')
            rust('<Leader>rk', { 'moveItem', 'up' }, 'Rust move item up')
            rust('<Leader>rj', { 'moveItem', 'down' }, 'Rust move item down')
        end

        -- LSP folding (functions, impl blocks, imports, ...), treesitter folds are the fallback
        if client and client:supports_method('textDocument/foldingRange') then
            for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
                require('util.folds').use_lsp(win)
            end
        end

        map({ 'n', 'x' }, '<Leader>a', function()
            require('tiny-code-action').code_action({})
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
        map('n', '<Leader>ci', function()
            Snacks.picker.lsp_incoming_calls()
        end, 'LSP incoming calls')
        map('n', '<Leader>co', function()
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

-- Without a file at startup (dashboard, `nvim .`), use the git root of the launch
-- directory for the first window. The global directory never changes.
vim.api.nvim_create_autocmd('VimEnter', {
    group = vim.api.nvim_create_augroup('cd_git_root', { clear = true }),
    desc = 'lcd to the git root of the starting directory when no file was opened',
    callback = function()
        if vim.api.nvim_buf_get_name(0) ~= '' and vim.bo.buftype == '' then
            return -- a file was opened: the BufEnter autocmd below already handled it
        end
        if vim.fn.haslocaldir(0) == 1 then
            return
        end
        local cwd = vim.fn.getcwd()
        local root = Snacks.git.get_root(cwd)
        if root and root ~= cwd then
            vim.cmd.lcd({ vim.fn.fnameescape(root), mods = { silent = true } })
        end
    end,
})

-- Window-local chdir to the git root of the file being shown
vim.api.nvim_create_autocmd('BufEnter', {
    group = vim.api.nvim_create_augroup('lcd_git_root', { clear = true }),
    desc = 'lcd to the git root of the current file (window-local)',
    callback = function(ev)
        -- skip special buffers (oil, terminals, help, quickfix) and floating windows
        if vim.bo[ev.buf].buftype ~= '' or vim.api.nvim_win_get_config(0).relative ~= '' then
            return
        end
        local name = vim.api.nvim_buf_get_name(ev.buf)
        if name == '' or name:match('^%a[%w+.-]*://') then
            return
        end
        local root = Snacks.git.get_root(name)
        local cwd = vim.fn.getcwd(0)
        -- A local directory that is itself a git root came from this autocmd, possibly
        -- inherited by a new split or tab. Any other local directory was set by hand
        -- with :lcd (a subdirectory or a non-repo path) and is left alone.
        local automatic = vim.fn.haslocaldir(0) == 1 and Snacks.git.get_root(cwd) == cwd
        if not root then
            if automatic then
                -- file outside any repo: unset the window-local directory
                vim.cmd.lcd({ bang = true, mods = { silent = true } })
            end
            return
        end
        if cwd == root or (vim.fn.haslocaldir(0) == 1 and not automatic) then
            return
        end
        vim.cmd.lcd({ vim.fn.fnameescape(root), mods = { silent = true } })
    end,
})

-- New Rust files: rustaceanvim finds no project root until the file exists,
-- so start rust-analyzer again after the first write
local rust_new_file = vim.api.nvim_create_augroup('rust_new_file', { clear = true })
vim.api.nvim_create_autocmd('BufNewFile', {
    group = rust_new_file,
    pattern = '*.rs',
    callback = function(ev)
        vim.api.nvim_create_autocmd('BufWritePost', {
            group = rust_new_file,
            buf = ev.buf,
            once = true,
            callback = function()
                -- drop the standalone client started before the file existed
                for _, client in ipairs(vim.lsp.get_clients({ bufnr = ev.buf, name = 'rust-analyzer' })) do
                    vim.lsp.buf_detach_client(ev.buf, client.id)
                    if vim.tbl_isempty(client.attached_buffers) then
                        client:stop()
                    end
                end
                require('rustaceanvim.lsp').start(ev.buf)
            end,
        })
    end,
})

-- No "[Process exited 0]" in the dashboard's terminal sections
vim.api.nvim_create_autocmd('TermClose', {
    group = vim.api.nvim_create_augroup('dashboard_exitmsg', { clear = true }),
    desc = 'Remove the exit message from dashboard terminals',
    callback = function(ev)
        -- deferred: Neovim may add the message later, and snacks sets the filetype when it shows the buffer
        vim.defer_fn(function()
            if vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].filetype == 'snacks_dashboard' then
                local ns = vim.api.nvim_create_namespace('nvim.terminal.exitmsg')
                vim.api.nvim_buf_clear_namespace(ev.buf, ns, 0, -1)
            end
        end, 50)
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
