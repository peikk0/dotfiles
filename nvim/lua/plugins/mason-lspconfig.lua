-- https://github.com/mason-org/mason-lspconfig.nvim
return {
    'mason-org/mason-lspconfig.nvim',
    -- after the UI is up: start server installs, then enable LSP (re-triggers FileType on open buffers)
    event = 'VeryLazy',
    dependencies = {
        'mason-org/mason.nvim',
        'neovim/nvim-lspconfig',
    },
    ---@module 'mason-lspconfig'
    ---@type MasonLspconfigSettings
    opts = {
        ensure_installed = {
            'bashls',
            'clangd',
            'dockerls',
            'fish_lsp',
            'harper_ls',
            'jsonls',
            'helm_ls',
            'herb_ls',
            'lua_ls',
            'marksman',
            'pyrefly',
            'rubocop',
            'ruby_lsp',
            'ruff',
            'terraformls',
            'tombi',
            'vimls',
            'yamlls',
        },
        automatic_enable = {
            exclude = {
                -- rustaceanvim handles this one
                'rust_analyzer',
            },
        },
    },
}
