-- https://github.com/jmbuhr/otter.nvim
-- LSP features for code embedded in other files: markdown code blocks, scripts in mise configs
return {
    'jmbuhr/otter.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    lazy = true, -- loaded by the first matching file
    opts = {},
    init = function()
        vim.api.nvim_create_autocmd('FileType', {
            group = vim.api.nvim_create_augroup('otter_activate', { clear = true }),
            pattern = { 'markdown', 'toml' },
            desc = 'Language servers for embedded code',
            callback = function(args)
                -- files only, not the markdown of hover windows and pickers
                if vim.bo[args.buf].buftype == '' then
                    require('otter').activate()
                end
            end,
        })
    end,
}
