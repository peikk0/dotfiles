-- https://github.com/SmiteshP/nvim-navic
-- Breadcrumbs (module > type > function) for the winbar, from the language server
return {
    'SmiteshP/nvim-navic',
    -- not lazy on LspAttach: its attach autocmd must exist before the first server attaches
    lazy = false,
    ---@module 'nvim-navic'
    ---@type Options|{}
    opts = {
        lsp = {
            auto_attach = true,
            preference = { 'marksman', 'helm_ls' }, -- where two servers offer symbols
        },
    },
    config = function(_, opts)
        require('nvim-navic').setup(opts)
        require('util.lualine.breadcrumbs').setup()
    end,
}
