-- https://github.com/qvalentin/helm-ls.nvim
return {
    'qvalentin/helm-ls.nvim',
    ft = 'helm',
    ---@module 'helm-ls'
    ---@type Config
    opts = {
        conceal_templates = {
            enabled = false,
        },
    },
}
