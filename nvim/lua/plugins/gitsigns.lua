-- https://github.com/lewis6991/gitsigns.nvim
return {
    'lewis6991/gitsigns.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    ---@module 'gitsigns'
    ---@type Gitsigns.Config|{}
    opts = {
        signs = {
            ---@diagnostic disable-next-line: missing-fields
            add = { text = '+' },
        },
        signs_staged = {
            ---@diagnostic disable-next-line: missing-fields
            add = { text = '+' },
        },
        on_attach = function(bufnr)
            local gitsigns = require('gitsigns')

            local function map(mode, lhs, rhs, desc)
                vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = 'Git: ' .. desc })
            end

            -- Navigation
            map('n', ']c', function()
                if vim.wo.diff then
                    vim.cmd.normal({ ']c', bang = true })
                else
                    gitsigns.nav_hunk('next')
                end
            end, 'next hunk')

            map('n', '[c', function()
                if vim.wo.diff then
                    vim.cmd.normal({ '[c', bang = true })
                else
                    gitsigns.nav_hunk('prev')
                end
            end, 'previous hunk')

            -- Actions
            map('n', '<Leader>hs', gitsigns.stage_hunk, 'stage hunk')
            map('n', '<Leader>hr', gitsigns.reset_hunk, 'reset hunk')

            map('v', '<Leader>hs', function()
                gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
            end, 'stage selected lines')

            map('v', '<Leader>hr', function()
                gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
            end, 'reset selected lines')

            map('n', '<Leader>hS', gitsigns.stage_buffer, 'stage buffer')
            map('n', '<Leader>hR', gitsigns.reset_buffer, 'reset buffer')
            map('n', '<Leader>hp', gitsigns.preview_hunk, 'preview hunk')
            map('n', '<Leader>hi', gitsigns.preview_hunk_inline, 'preview hunk inline')

            map('n', '<Leader>hb', function()
                gitsigns.blame_line({ full = true })
            end, 'blame line')

            map('n', '<Leader>hd', gitsigns.diffthis, 'diff against the index')

            map('n', '<Leader>hD', function()
                gitsigns.diffthis('~')
            end, 'diff against the last commit')

            map('n', '<Leader>hQ', function()
                gitsigns.setqflist('all')
            end, 'all hunks to quickfix')
            map('n', '<Leader>hq', gitsigns.setqflist, 'buffer hunks to quickfix')

            -- Text object
            map({ 'o', 'x' }, 'ih', gitsigns.select_hunk, 'hunk')
        end,
    },
}
