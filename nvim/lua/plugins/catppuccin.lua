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
            lualine = {
                -- greyed out statusline for inactive windows, same blocks as the active one
                all = function(C)
                    return {
                        inactive = {
                            a = { bg = C.surface1, fg = C.overlay2 },
                            b = { bg = C.surface0, fg = C.overlay1, gui = '' }, -- the default is bold
                            c = { bg = C.mantle, fg = C.overlay0 },
                        },
                    }
                end,
            },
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
            return hls
        end,
    },
    init = function()
        vim.cmd.colorscheme('catppuccin-nvim')
    end,
}
