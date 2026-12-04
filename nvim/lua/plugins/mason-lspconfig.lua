-- https://github.com/mason-org/mason-lspconfig.nvim
return {
    'mason-org/mason-lspconfig.nvim',
    dependencies = {
        'mason-org/mason.nvim',
        'neovim/nvim-lspconfig',
    },
    ---@module 'mason-lspconfig'
    ---@type MasonLspconfigSettings
    opts = {
        ensure_installed = {
            'bashls',
            'jsonls',
            'helm_ls',
            'lua_ls',
            'pyrefly',
            'ruff',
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
