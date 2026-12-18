-- https://github.com/stevearc/conform.nvim

return {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    ---@module 'conform'
    ---@type conform.setupOpts
    opts = {
        default_format_opts = {
            lsp_format = 'fallback',
        },
        formatters = {
            rubocop = {
                command = function(_, ctx)
                    return (require('util.rubocop').command(ctx.buf))
                end,
                prepend_args = function(_, ctx)
                    local _, args = require('util.rubocop').command(ctx.buf)
                    return args
                end,
                -- where bundler looks for the Gemfile
                cwd = function(_, ctx)
                    return vim.fs.root(ctx.buf, 'Gemfile')
                end,
            },
            shfmt = {
                args = { '-i', '2', '-ci' },
            },
        },
        formatters_by_ft = {
            bash = { 'shfmt' },
            dockerfile = { 'dockerfmt' },
            go = { 'goimports', 'gofumpt' },
            hcl = { 'hcl' }, -- hclfmt
            json = { 'prettier' },
            jsonc = { 'prettier' },
            lua = { 'stylua' },
            python = { 'ruff_fix', 'ruff_organize_imports', 'ruff_format' },
            ruby = { 'rubocop' },
            rust = { 'rustfmt' },
            sh = { 'shfmt' },
            terraform = function(bufnr)
                if vim.endswith(vim.api.nvim_buf_get_name(bufnr), '.tofu') then
                    return { 'tofu_fmt' }
                end
                return { 'terraform_fmt' }
            end,
            ['terraform-vars'] = { 'terraform_fmt' },
            yaml = { 'yamlfmt' },
        },
        format_on_save = function(bufnr)
            if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
                return
            end
            return { timeout_ms = 500 }
        end,
    },
    init = function()
        vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

        vim.api.nvim_create_user_command('FormatDisable', function(args)
            if args.bang then
                -- FormatDisable! disables formatting for this buffer only
                vim.b.disable_autoformat = true
            else
                vim.g.disable_autoformat = true
            end
        end, {
            desc = 'Disable autoformat-on-save',
            bang = true,
        })
        vim.api.nvim_create_user_command('FormatEnable', function()
            vim.b.disable_autoformat = false
            vim.g.disable_autoformat = false
        end, {
            desc = 'Re-enable autoformat-on-save',
        })
    end,
}
