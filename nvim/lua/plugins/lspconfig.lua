-- https://github.com/neovim/nvim-lspconfig
return {
    'neovim/nvim-lspconfig',
    -- loaded by mason-lspconfig; config (not init) so lsp/*.lua is on the runtimepath first
    lazy = true,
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
        vim.lsp.enable('helm_ls')
        vim.lsp.enable('yamlls')

        -- Harper: grammar and spell checking (comments in code, full text in markdown/commits)
        vim.lsp.config('harper_ls', {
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
    end,
}
