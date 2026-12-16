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
        html = {
            -- render-markdown hides these tags, and applies the icon and highlight if any
            tag = {
                a = { scope_highlight = '@markup.link.label' },
                b = { scope_highlight = '@markup.strong' },
                strong = { scope_highlight = '@markup.strong' },
                i = { scope_highlight = '@markup.italic' },
                em = { scope_highlight = '@markup.italic' },
                del = { scope_highlight = '@markup.strikethrough' },
                s = { scope_highlight = '@markup.strikethrough' },
                code = { scope_highlight = 'RenderMarkdownCodeInline' },
                kbd = { scope_highlight = 'RenderMarkdownCodeInline' },
                h1 = { scope_highlight = '@markup.heading.1.markdown' },
                h2 = { scope_highlight = '@markup.heading.2.markdown' },
                h3 = { scope_highlight = '@markup.heading.3.markdown' },
                h4 = { scope_highlight = '@markup.heading.4.markdown' },
                h5 = { scope_highlight = '@markup.heading.5.markdown' },
                h6 = { scope_highlight = '@markup.heading.6.markdown' },
                summary = { icon = '▸ ', highlight = '@markup.strong', scope_highlight = '@markup.strong' },
                li = { icon = '• ', highlight = 'RenderMarkdownBullet' },
                img = { icon = '󰋩 ', highlight = 'RenderMarkdownLink' },
                blockquote = {
                    icon = '▋ ',
                    highlight = 'RenderMarkdownQuote',
                    scope_highlight = 'RenderMarkdownQuote',
                },
                br = {},
                details = {},
                div = {},
                p = {},
                span = {},
                sub = {},
                sup = {},
                ul = {},
                ol = {},
            },
        },
        completions = {
            lsp = {
                enabled = true,
            },
        },
    },
}
