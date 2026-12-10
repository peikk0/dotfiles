-- https://github.com/nvim-neotest/neotest
return {
    'nvim-neotest/neotest',
    dependencies = {
        'nvim-neotest/nvim-nio',
        'nvim-lua/plenary.nvim',
        'nvim-treesitter/nvim-treesitter',
        'mrcjkb/rustaceanvim',
        'fredrikaverpil/neotest-golang',
        'leoluz/nvim-dap-go', -- debug Go tests
    },
    cmd = 'Neotest',
    init = function()
        -- close neotest's windows with q
        vim.api.nvim_create_autocmd('FileType', {
            group = vim.api.nvim_create_augroup('neotest_close', { clear = true }),
            pattern = { 'neotest-output', 'neotest-output-panel', 'neotest-attach', 'neotest-summary' },
            callback = function(ev)
                vim.keymap.set('n', 'q', '<Cmd>close<CR>', { buf = ev.buf, desc = 'Close window' })
            end,
        })
    end,
    keys = {
        {
            '<Leader>tr',
            function()
                require('neotest').run.run()
            end,
            desc = 'Run nearest test',
        },
        {
            '<Leader>tt',
            function()
                require('neotest').run.run(vim.fn.expand('%'))
            end,
            desc = 'Run file tests',
        },
        {
            '<Leader>tT',
            function()
                require('neotest').run.run(vim.uv.cwd())
            end,
            desc = 'Run all tests',
        },
        {
            '<Leader>tl',
            function()
                require('neotest').run.run_last()
            end,
            desc = 'Run last test',
        },
        {
            '<Leader>td',
            function()
                require('neotest').run.run({ strategy = 'dap' })
            end,
            desc = 'Debug nearest test',
        },
        {
            '<Leader>ts',
            function()
                require('neotest').summary.toggle()
            end,
            desc = 'Toggle test summary',
        },
        {
            '<Leader>to',
            function()
                -- like LSP hover: press again to enter the float
                require('neotest').output.open({ auto_close = true })
            end,
            desc = 'Show test output',
        },
        {
            '<Leader>tO',
            function()
                require('neotest').output_panel.toggle()
            end,
            desc = 'Toggle test output panel',
        },
        {
            '<Leader>tS',
            function()
                require('neotest').run.stop()
            end,
            desc = 'Stop tests',
        },
        {
            '<Leader>tW',
            function()
                require('neotest').watch.toggle(vim.fn.expand('%'))
            end,
            desc = 'Toggle test watch (file)',
        },
        {
            ']t',
            function()
                require('neotest').jump.next({ status = 'failed' })
            end,
            desc = 'Next failed test',
        },
        {
            '[t',
            function()
                require('neotest').jump.prev({ status = 'failed' })
            end,
            desc = 'Previous failed test',
        },
    },
    ---@module 'neotest'
    ---@return neotest.Config
    opts = function()
        return {
            adapters = {
                require('rustaceanvim.neotest'),
                require('neotest-golang')({
                    runner = 'gotestsum', -- JSON to a file, more reliable than `go test -json` on stdout
                    go_test_args = { '-v', '-race', '-count=1' },
                }),
            },
        }
    end,
}
