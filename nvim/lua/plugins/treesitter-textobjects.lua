-- https://github.com/nvim-treesitter/nvim-treesitter-textobjects
return {
    'nvim-treesitter/nvim-treesitter-textobjects',
    lazy = true, -- loaded by nvim-surround
    ---@module 'nvim-treesitter-textobjects'
    ---@type TSTextObjects.UserConfig
    opts = {},
    init = function()
        -- Disable entire built-in ftplugin mappings to avoid conflicts.
        -- See https://github.com/neovim/neovim/tree/master/runtime/ftplugin for built-in ftplugins.
        vim.g.no_plugin_maps = true
    end,
}
