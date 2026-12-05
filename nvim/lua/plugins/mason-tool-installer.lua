-- https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim
return {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    event = 'VeryLazy',
    dependencies = { 'mason-org/mason.nvim' },
    ---@module 'mason-tool-installer'
    ---@type MasonToolInstallerSettings
    opts = {
        ensure_installed = {
            'codelldb',
            'prettier',
            'shellcheck',
            'shfmt',
            'stylua',
            'yamlfmt',
        },
    },
}
