-- https://github.com/folke/which-key.nvim
return {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    ---@module 'which-key'
    ---@type wk.Opts
    opts = {
        icons = {
            -- matched against the lowercased descriptions, before the built-in rules
            rules = {
                { pattern = 'opencode', icon = '󰚩 ', color = 'purple' },
                { pattern = 'dap', icon = '󰃤 ', color = 'red' },
                { pattern = 'rust', icon = '󱘗 ', color = 'orange' },
                { pattern = 'crates', icon = '󰏖 ', color = 'orange' },
                { pattern = 'lsp', icon = '󰅩 ', color = 'blue' },
                { pattern = 'hunk', icon = ' ', color = 'orange' },
                { pattern = '^git:', icon = '󰊢 ', color = 'orange' },
                { pattern = 'test', icon = '󰙨 ', color = 'green' },
                { pattern = 'trouble', icon = '󰗖 ', color = 'red' },
                { pattern = 'revert', icon = '󰕌 ', color = 'yellow' },
                { pattern = 'history', icon = '󰋚 ', color = 'azure' },
                { pattern = 'grep', icon = '󰍉 ', color = 'green' },
            },
        },
        spec = {
            { '<Leader>c', group = 'code / crates' },
            { '<Leader>d', group = 'debug' },
            { '<Leader>f', group = 'find' },
            { '<Leader>g', group = 'git' },
            { '<Leader>h', group = 'hunks' },
            { '<Leader>o', group = 'opencode' },
            { '<Leader>oD', group = 'opencode debug' },
            { '<Leader>or', group = 'revert' },
            { '<Leader>ot', group = 'output toggles' },
            { '<Leader>q', group = 'session' },
            { '<Leader>r', group = 'rust' },
            { '<Leader>s', group = 'search' },
            { '<Leader>t', group = 'test' },
            { '<Leader>u', group = 'toggle' },
            { '<Leader>x', group = 'diagnostics' },
        },
    },
}
