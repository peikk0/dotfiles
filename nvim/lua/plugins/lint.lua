-- https://github.com/mfussenegger/nvim-lint
return {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPost', 'BufNewFile' },
    config = function()
        local lint = require('lint')
        lint.linters_by_ft = {
            dockerfile = { 'hadolint', 'trivy' },
            go = { 'golangcilint' },
            make = { 'checkmake' },
            terraform = { 'tflint', 'trivy' },
            yaml = { 'trivy' }, -- Kubernetes manifests
        }
        vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost', 'InsertLeave' }, {
            group = vim.api.nvim_create_augroup('nvim_lint', { clear = true }),
            desc = 'Lint the buffer',
            callback = function()
                lint.try_lint()
            end,
        })
        -- the plugin loads on the first file, after its BufReadPost
        lint.try_lint()
    end,
}
