-- The <Leader>u toggle keymaps, set up by plugins/snacks.lua once everything has loaded
local M = {}

function M.setup()
    Snacks.toggle.option('spell', { name = 'Spelling' }):map('<Leader>us')
    Snacks.toggle.option('wrap', { name = 'Wrap' }):map('<Leader>uw')
    Snacks.toggle.diagnostics():map('<Leader>ud')
    Snacks.toggle.inlay_hints():map('<Leader>uh')
    Snacks.toggle.indent():map('<Leader>ug')
    Snacks.toggle.dim():map('<Leader>uD')
    Snacks.toggle
        .new({
            id = 'harper',
            name = 'Harper',
            get = function()
                return #vim.lsp.get_clients({ bufnr = 0, name = 'harper_ls' }) > 0
            end,
            set = function(state)
                local buf = vim.api.nvim_get_current_buf()
                if state then
                    -- attach to this buffer, even in a filetype Harper is not enabled for
                    local config = vim.deepcopy(vim.lsp.config.harper_ls)
                    config.root_dir = vim.fs.root(buf, { '.harper-dictionary.txt', '.git' }) or vim.fn.getcwd()
                    vim.lsp.start(config --[[@as vim.lsp.ClientConfig]], { bufnr = buf })
                else
                    for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf, name = 'harper_ls' })) do
                        vim.lsp.buf_detach_client(buf, client.id)
                    end
                end
            end,
        })
        :map('<Leader>uH')
    Snacks.toggle
        .new({
            id = 'treesitter_context',
            name = 'Treesitter Context',
            get = function()
                return require('treesitter-context').enabled()
            end,
            set = function(state)
                if state then
                    require('treesitter-context').enable()
                else
                    require('treesitter-context').disable()
                end
            end,
        })
        :map('<Leader>ut')
    Snacks.toggle
        .new({
            id = 'autoformat',
            name = 'Autoformat (buffer)',
            get = function()
                return not vim.b.disable_autoformat
            end,
            set = function(state)
                vim.b.disable_autoformat = not state
            end,
        })
        :map('<Leader>uf')
    Snacks.toggle
        .new({
            id = 'git_blame',
            name = 'Git Line Blame',
            get = function()
                return require('gitsigns.config').config.current_line_blame
            end,
            set = function(state)
                require('gitsigns').toggle_current_line_blame(state)
            end,
        })
        :map('<Leader>ub')
    Snacks.toggle
        .new({
            id = 'git_word_diff',
            name = 'Git Word Diff',
            get = function()
                return require('gitsigns.config').config.word_diff
            end,
            set = function(state)
                require('gitsigns').toggle_word_diff(state)
            end,
        })
        :map('<Leader>uW')
    Snacks.toggle
        .new({
            id = 'fade_inactive',
            name = 'Fade Inactive Windows',
            get = function()
                return vim.g.vimade_running == 1
            end,
            set = function(state)
                if state then
                    vim.cmd.VimadeEnable()
                else
                    vim.cmd.VimadeDisable()
                end
            end,
        })
        :map('<Leader>uv')
end

return M
