-- https://github.com/neovim/nvim-lspconfig
return {
    'neovim/nvim-lspconfig',
    -- after the UI is up (enabling also attaches to the buffers already open).
    -- config (not init) so lsp/*.lua is on the runtimepath first
    event = 'VeryLazy',
    config = function()
        -- helm-ls
        vim.lsp.config('helm_ls', {
            settings = {
                ['helm-ls'] = {
                    yamlls = {
                        path = 'yaml-language-server',
                    },
                },
            },
        })

        -- Kubernetes schema for plain manifests, recognised by their path
        -- (elsewhere, start the file with `# yaml-language-server: $schema=<url>`)
        vim.lsp.config('yamlls', {
            settings = {
                yaml = {
                    -- the catalogue comes from SchemaStore.nvim instead
                    schemaStore = { enable = false, url = '' },
                    schemas = vim.tbl_extend('error', require('schemastore').yaml.schemas(), {
                        kubernetes = {
                            '{k8s,kubernetes,manifests}/**/*.{yaml,yml}',
                            '*.k8s.{yaml,yml}',
                            '!{kustomization,Chart}.{yaml,yml}',
                        },
                    }),
                },
            },
        })
        vim.lsp.config('jsonls', {
            settings = {
                json = {
                    schemas = require('schemastore').json.schemas(),
                    validate = { enable = true },
                },
            },
        })

        -- Ruby: diagnostics come from the rubocop server and formatting from conform,
        -- so ruby-lsp does neither
        vim.lsp.config('ruby_lsp', {
            -- ruby-lsp writes .ruby-lsp/ into its working directory, so give files
            -- outside any project one under the cache directory
            cmd = function(dispatchers, config)
                local cwd = config.root_dir
                if not cwd then
                    cwd = vim.fn.stdpath('cache') .. '/ruby-lsp'
                    vim.fn.mkdir(cwd, 'p')
                end
                return vim.lsp.rpc.start({ 'ruby-lsp' }, dispatchers, { cwd = cwd })
            end,
            init_options = { formatter = 'none', linters = {} },
        })
        vim.lsp.config('rubocop', {
            cmd = function(dispatchers, config)
                local command, args = require('util.rubocop').command(config.root_dir or vim.fn.getcwd())
                local argv = vim.list_extend({ command }, args)
                argv[#argv + 1] = '--lsp'
                return vim.lsp.rpc.start(argv, dispatchers, { cwd = config.root_dir })
            end,
        })
        -- Herb: ERB templates only, not plain HTML
        vim.lsp.config('herb_ls', { filetypes = { 'eruby' } })

        -- Harper: grammar and spell checking, on for document filetypes only
        -- (toggle it per buffer with <Leader>uH, which also works in code files)
        vim.lsp.config('harper_ls', {
            filetypes = { 'markdown', 'asciidoc', 'gitcommit', 'jjdescription', 'tex', 'typst', 'org', 'mail', 'text' },
            settings = {
                ['harper-ls'] = {
                    dialect = 'British',
                    linters = {
                        SentenceCapitalization = false,
                        LongSentences = false,
                    },
                },
            },
        })

        -- tombi formats TOML, mise files included
        vim.lsp.config('mise', { init_options = { formatting = false } })

        local terraform = require('util.terraform')
        vim.lsp.config('terraformls', { root_dir = terraform.root_dir({ tofu = false }) })
        vim.lsp.config('tofu_ls', { root_dir = terraform.root_dir({ tofu = true }) })

        -- the servers are installed by mise (~/.config/mise/conf.d/tools.toml).
        -- rust_analyzer is installed by rustup instead, and started by rustaceanvim
        vim.lsp.enable({
            'bashls',
            'clangd',
            'dockerls',
            'fish_lsp',
            'harper_ls',
            'helm_ls',
            'herb_ls',
            'jsonls',
            'lua_ls',
            'marksman',
            'mise',
            'pyrefly',
            'rubocop',
            'ruby_lsp',
            'ruff',
            'terraformls',
            'tofu_ls',
            'tombi',
            'vimls',
            'yamlls',
        })
    end,
}
