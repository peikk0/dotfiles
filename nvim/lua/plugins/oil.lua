-- https://github.com/stevearc/oil.nvim
return {
    'stevearc/oil.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    lazy = false,
    init = function()
        -- LSP-aware file renames (updates imports) when moving files in oil
        vim.api.nvim_create_autocmd('User', {
            pattern = 'OilActionsPost',
            callback = function(event)
                if event.data.actions[1].type == 'move' then
                    Snacks.rename.on_rename_file(event.data.actions[1].src_url, event.data.actions[1].dest_url)
                end
            end,
        })
    end,
    ---@module 'oil'
    ---@type oil.SetupOpts
    opts = {},
}
