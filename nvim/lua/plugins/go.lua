-- https://github.com/ray-x/go.nvim
return {
    'ray-x/go.nvim',
    dependencies = {
        'ray-x/guihua.lua',
        'neovim/nvim-lspconfig',
        'nvim-treesitter/nvim-treesitter',
    },
    ft = { 'go', 'gomod' },
    build = function()
        require('go.install').update_all()
    end,
    opts = {
        -- a table is merged into go.nvim's gopls settings
        lsp_cfg = {
            settings = {
                gopls = {
                    hints = {
                        assignVariableTypes = true,
                        compositeLiteralFields = true,
                        compositeLiteralTypes = true,
                        constantValues = true,
                        functionTypeParameters = true,
                        parameterNames = true,
                        rangeVariableTypes = true,
                    },
                },
            },
        },
        lsp_codelens = false,
        gopls_cmd = { 'gopls' },
        lsp_keymaps = false,
        go_input = function()
            return vim.ui.input
        end,
        go_select = function()
            return vim.ui.select
        end,
    },
}
