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
            navic = { enabled = true, custom_bg = 'lualine' },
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
            -- the lualine theme and components (util/lualine/) use these, all on the bar background
            local bars = {
                MyBarModeNormal = { fg = C.blue, style = { 'bold' } },
                MyBarModeInsert = { fg = C.green, style = { 'bold' } },
                MyBarModeVisual = { fg = C.mauve, style = { 'bold' } },
                MyBarModeReplace = { fg = C.red, style = { 'bold' } },
                MyBarModeCommand = { fg = C.peach, style = { 'bold' } },
                MyBarModeTerminal = { fg = C.green, style = { 'bold' } },
                MyBarText = { fg = C.text },
                MyBarSecondary = { fg = C.sapphire },
                MyBarInactive = { fg = C.overlay1 }, -- not bold, even for the mode

                MyStatuslineProject = { fg = C.sapphire },
                MyStatuslineBranch = { fg = C.sky },
                MyStatuslineGitState = { fg = C.peach, style = { 'bold' } },
                MyStatuslineGitConflicted = { fg = C.red },
                MyStatuslineGitStashed = { fg = C.lavender },
                MyStatuslineGitDeleted = { fg = C.red },
                MyStatuslineGitRenamed = { fg = C.mauve },
                MyStatuslineGitModified = { fg = C.yellow },
                MyStatuslineGitStaged = { fg = C.green },
                MyStatuslineGitUntracked = { fg = C.sky },
                MyStatuslineGitAhead = { fg = C.teal },
                MyStatuslineGitBehind = { fg = C.peach },
                MyStatuslineGitDiverged = { fg = C.maroon },
                MyStatuslineDebug = { fg = C.peach },
                MyStatuslineTests = { fg = C.mauve },
                MyStatuslineTestsPassed = { fg = C.green },
                MyStatuslineTestsFailed = { fg = C.red },
                MyStatuslineTestsRunning = { fg = C.yellow },
                MyStatuslineLsp = { fg = C.sapphire },
                MyStatuslineUpdates = { fg = C.peach }, -- not bold, unlike the mode

                -- the winbar, left to right. A gradient: blue to sapphire on the left, teal back to blue
                -- on the right
                MyWinbarPath = { fg = C.blue },
                MyWinbarCrumbSep = { fg = C.overlay2 },
                MyWinbarFileInfo = { fg = C.teal },
                MyWinbarTreesitterActive = { fg = C.teal },
                MyWinbarTreesitterOff = { fg = C.overlay1 },
                MyWinbarTreesitterMissing = { fg = C.peach },
                MyWinbarFiletype = { fg = C.sky },
                MyWinbarPosition = { fg = C.blue }, -- not bold, unlike the mode
            }
            for name, hl in pairs(bars) do
                hls[name] = vim.tbl_extend('error', hl, { bg = C.mantle })
            end
            -- breadcrumbs separator in the winbar, dimmer than the default
            hls.NavicSeparator = { fg = C.overlay2, bg = C.mantle }
            -- tab labels, see util/lualine/tabline.lua
            hls.MyTabLabelActive = { fg = C.lavender, style = { 'bold' } }
            hls.MyTabLabelInactive = { fg = C.overlay1 }
            hls.MyTabLabelModified = { fg = C.peach }
            -- dashboard logo gradient, left to right, with 4 steps between each colour
            local stops = { C.blue, C.sapphire, C.sky, C.teal, C.green }
            for i = 1, #stops - 1 do
                for step = 0, 3 do
                    hls['MyDashboardLogo' .. (i - 1) * 4 + step + 1] = { fg = blend(stops[i + 1], stops[i], step / 4) }
                end
            end
            hls['MyDashboardLogo' .. (#stops - 1) * 4 + 1] = { fg = stops[#stops] }
            return hls
        end,
    },
    init = function()
        vim.cmd.colorscheme('catppuccin-nvim')
    end,
}
