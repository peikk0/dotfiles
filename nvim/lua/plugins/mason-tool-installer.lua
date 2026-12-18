-- https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim
return {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    event = 'VeryLazy',
    dependencies = { 'mason-org/mason.nvim' },
    ---@module 'mason-tool-installer'
    ---@type MasonToolInstallerSettings
    opts = {
        ensure_installed = {
            'checkmake',
            'codelldb',
            'dockerfmt',
            'hadolint',
            'hclfmt',
            'prettier',
            'shellcheck',
            'shfmt',
            'stylua',
            'tflint',
            'trivy',
            'yamlfmt',
        },
    },
    config = function(_, opts)
        local installer = require('mason-tool-installer')
        installer.setup(opts)
        -- its own trigger is VimEnter, which has passed by VeryLazy
        installer.run_on_start()
    end,
}
