-- https://github.com/saghen/blink.cmp
return {
    'saghen/blink.cmp',
    event = { 'InsertEnter', 'CmdlineEnter' },
    dependencies = {
        'folke/lazydev.nvim',
        'rafamadriz/friendly-snippets',
        'saghen/blink.lib',
    },
    build = function()
        require('blink.cmp').build():pwait()
    end,
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
        completion = {
            documentation = {
                auto_show = true,
                auto_show_delay_ms = 500,
            },
            ghost_text = {
                enabled = true,
            },
            menu = {
                auto_show_delay_ms = 200,
                ---@diagnostic disable-next-line: missing-fields
                draw = {
                    treesitter = { 'lsp' },
                },
            },
            trigger = {
                show_in_snippet = false,
            },
        },
        keymap = { preset = 'super-tab' },
        signature = { enabled = true },
        sources = {
            default = { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' },
            providers = {
                lazydev = {
                    name = 'LazyDev',
                    module = 'lazydev.integrations.blink',
                    -- make lazydev completions top priority (see `:h blink.cmp`)
                    score_offset = 100,
                },
            },
        },
    },
}
