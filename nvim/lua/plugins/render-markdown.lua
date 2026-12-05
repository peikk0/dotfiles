-- https://github.com/MeanderingProgrammer/render-markdown.nvim
return {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = { 'markdown', 'opencode_output' },
    dependencies = {
        'nvim-treesitter/nvim-treesitter',
        'nvim-tree/nvim-web-devicons',
    },
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {
        file_types = { 'markdown', 'opencode_output' },
        overrides = {
            filetype = {
                -- keep the opencode.nvim output rendered on the cursor line too
                opencode_output = { anti_conceal = { enabled = false } },
            },
        },
        completions = {
            lsp = {
                enabled = true,
            },
        },
    },
}
