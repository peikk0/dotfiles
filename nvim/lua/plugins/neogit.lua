-- https://github.com/NeogitOrg/neogit
return {
    'NeogitOrg/neogit',
    dependencies = {
        'dlyongemallo/diffview-plus.nvim',
        'folke/snacks.nvim',
    },
    lazy = true,
    cmd = 'Neogit',
    keys = {
        {
            '<Leader>gg',
            function()
                vim.cmd.Neogit()
            end,
            desc = 'Show Neogit UI',
        },
    },
    ---@module 'neogit'
    ---@type NeogitConfig
    opts = {
        graph_style = 'unicode',
        integrations = {
            snacks = true,
        },
    },
}
