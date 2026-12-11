-- https://github.com/dlyongemallo/diffview-plus.nvim
-- (fork of https://github.com/sindrets/diffview.nvim)
return {
    -- 'sindrets/diffview.nvim'
    'dlyongemallo/diffview-plus.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    cmd = {
        'DiffviewOpen',
        'DiffviewToggle',
        'DiffviewFileHistory',
        'DiffviewDiffFiles',
        'DiffviewLog',
    },
    ---@module 'diffview'
    ---@type DiffviewConfig.user
    opts = {
        enhanced_diff_hl = true, -- removed lines in red on the left, dimmed filler
    },
    keys = {
        {
            '<Leader>gv',
            function()
                vim.cmd.DiffviewToggle()
            end,
            desc = 'Toggle Diffview',
        },
    },
}
