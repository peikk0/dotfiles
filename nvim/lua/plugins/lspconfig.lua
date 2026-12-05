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
    end,
}
