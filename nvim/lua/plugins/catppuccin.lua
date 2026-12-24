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
                BarModeNormal = { fg = C.blue, style = { 'bold' } },
                BarModeInsert = { fg = C.green, style = { 'bold' } },
                BarModeVisual = { fg = C.mauve, style = { 'bold' } },
                BarModeReplace = { fg = C.red, style = { 'bold' } },
                BarModeCommand = { fg = C.peach, style = { 'bold' } },
                BarModeTerminal = { fg = C.green, style = { 'bold' } },
                BarText = { fg = C.text },
                BarSecondary = { fg = C.sapphire },
                BarInactive = { fg = C.overlay1 }, -- not bold, even for the mode

                StatuslineProject = { fg = C.sapphire },
                StatuslineBranch = { fg = C.sky },
                StatuslineGitState = { fg = C.peach, style = { 'bold' } },
                StatuslineGitConflicted = { fg = C.red },
                StatuslineGitStashed = { fg = C.lavender },
                StatuslineGitDeleted = { fg = C.red },
                StatuslineGitRenamed = { fg = C.mauve },
                StatuslineGitModified = { fg = C.yellow },
                StatuslineGitStaged = { fg = C.green },
                StatuslineGitUntracked = { fg = C.sky },
                StatuslineGitAhead = { fg = C.teal },
                StatuslineGitBehind = { fg = C.peach },
                StatuslineGitDiverged = { fg = C.maroon },
                StatuslineDebug = { fg = C.peach },
                StatuslineTests = { fg = C.mauve },
                StatuslineTestsPassed = { fg = C.green },
                StatuslineTestsFailed = { fg = C.red },
                StatuslineTestsRunning = { fg = C.yellow },
                StatuslineLsp = { fg = C.sapphire },
                StatuslineUpdates = { fg = C.peach }, -- not bold, unlike the mode

                -- the winbar, left to right. A gradient: blue to sapphire on the left, teal back to blue
                -- on the right
                WinbarPath = { fg = C.blue },
                WinbarCrumbSep = { fg = C.overlay2 },
                WinbarFileInfo = { fg = C.teal },
                WinbarTreesitterActive = { fg = C.teal },
                WinbarTreesitterOff = { fg = C.overlay1 },
                WinbarTreesitterMissing = { fg = C.peach },
                WinbarFiletype = { fg = C.sky },
                WinbarPosition = { fg = C.blue }, -- not bold, unlike the mode
            }
            for name, hl in pairs(bars) do
                hls[name] = vim.tbl_extend('error', hl, { bg = C.mantle })
            end
            -- breadcrumbs separator in the winbar, dimmer than the default
            hls.NavicSeparator = { fg = C.overlay2, bg = C.mantle }
            -- tab labels, see util/lualine/tabline.lua
            hls.TabLabelActive = { fg = C.lavender, style = { 'bold' } }
            hls.TabLabelInactive = { fg = C.overlay1 }
            hls.TabLabelModified = { fg = C.peach }
            -- dashboard logo gradient, left to right, with 4 steps between each colour
            local stops = { C.blue, C.sapphire, C.sky, C.teal, C.green }
            for i = 1, #stops - 1 do
                for step = 0, 3 do
                    hls['DashboardLogo' .. (i - 1) * 4 + step + 1] = { fg = blend(stops[i + 1], stops[i], step / 4) }
                end
            end
            hls['DashboardLogo' .. (#stops - 1) * 4 + 1] = { fg = stops[#stops] }
            return hls
        end,
    },
    init = function()
        vim.cmd.colorscheme('catppuccin-nvim')
    end,
}
