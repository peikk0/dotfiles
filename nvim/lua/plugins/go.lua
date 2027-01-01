-- https://github.com/ray-x/go.nvim
return {
    'ray-x/go.nvim',
    dependencies = {
        'ray-x/guihua.lua',
        'neovim/nvim-lspconfig',
        'nvim-treesitter/nvim-treesitter',
    },
    ft = { 'go', 'gomod' },
    opts = {
        -- Let mise manage gopls and bypass go.nvim's automatic installer.
        gopls_cmd = { 'gopls' },
        lsp_codelens = false,
        lsp_keymaps = false,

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

        go_input = function()
            return vim.ui.input
        end,
        go_select = function()
            return vim.ui.select
        end,
    },
}
