-- https://github.com/catppuccin/nvim
return {
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = false,
    priority = 1000,
    ---@module 'catppuccin'
    ---@type CatppuccinOptions
    opts = {
        flavour = 'mocha',
        transparent_background = false,
        integrations = {
            blink_cmp = true,
            blink_pairs = true,
            dap = true,
            diffview = true,
            gitsigns = true,
            lsp_trouble = true,
            mason = true,
            neogit = true,
            neotest = true,
            nvim_surround = true,
            render_markdown = true,
            snacks = { enabled = true },
            treesitter_context = true,
        },
        custom_highlights = function(C)
            local blend = require('catppuccin.utils.colors').blend
            local cols = { C.red, C.peach, C.yellow, C.green, C.sapphire, C.blue, C.mauve, C.pink }
            local hls = {}
            for i, c in ipairs(cols) do
                hls['SnacksIndent' .. i] = { fg = blend(c, C.base, 0.6) }
                hls['SnacksIndentScope' .. i] = { fg = c }
            end
            -- tab labels, see util/tabline.lua
            hls.TabLabelActive = { fg = C.lavender, style = { 'bold' } }
            hls.TabLabelInactive = { fg = C.overlay1 }
            hls.TabLabelModified = { fg = C.peach }
            return hls
        end,
    },
    init = function()
        vim.cmd.colorscheme('catppuccin-nvim')
    end,
}
