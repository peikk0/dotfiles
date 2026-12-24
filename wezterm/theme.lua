-- Themes are indexed by name, which must also be a built-in wezterm color scheme.
-- Each theme sets every role. Colour names are private to the theme.
local themes = {}

-- The roles shared by the Catppuccin flavours, from their palette
local function catppuccin(c)
    return {
        -- Palette colours without an ANSI name, for applications to use by index. 16 and 17 are Catppuccin's
        -- own, the rest follow the order of its palette
        Indexed = {
            [16] = c.peach,
            [17] = c.rosewater,
            [18] = c.flamingo,
            [19] = c.mauve,
            [20] = c.maroon,
            [21] = c.sky,
            [22] = c.sapphire,
            [23] = c.lavender,
            [24] = c.text,
            [25] = c.overlay2,
            [26] = c.overlay1,
            [27] = c.overlay0,
            [28] = c.surface0,
            [29] = c.base,
            [30] = c.mantle,
            [31] = c.crust,
        },

        -- Tabs
        TabActive = c.mauve,
        TabActiveZoomed = c.peach,
        TabHover = c.subtext1,
        TabInactive = c.overlay1,

        -- Status bar
        BarBackground = c.base,
        BarModeCopy = c.yellow,
        BarModeNormal = c.blue,
        BarModePrefix = c.mauve,
        BarModeSearch = c.green,
        BarPresenting = c.teal,
        BarWorkspace = c.lavender,

        -- Title bar
        TitlebarBackground = c.base,
        TitlebarActive = c.blue,
        TitlebarInactive = c.overlay0,

        -- Command palette
        PaletteBackground = c.surface0,
        PaletteText = c.text,

        -- Overlays: launcher, input selector, copy mode, quick select
        ComposeCursor = c.mauve,
        CopyMatchActiveBackground = c.peach,
        CopyMatchActiveText = c.crust,
        CopyMatchInactiveBackground = c.surface2,
        CopyMatchInactiveText = c.text,
        LabelBackground = c.surface1,
        LabelText = c.text,
        QuickSelectLabelBackground = c.peach,
        QuickSelectLabelText = c.crust,
        QuickSelectMatchBackground = c.surface1,
        QuickSelectMatchText = c.text,
    }
end

themes['Catppuccin Mocha'] = function()
    local c = {
        rosewater = '#F5E0DC',
        flamingo = '#F2CDCD',
        pink = '#F5C2E7',
        mauve = '#CBA6F7',
        red = '#F38BA8',
        maroon = '#EBA0AC',
        peach = '#FAB387',
        yellow = '#F9E2AF',
        green = '#A6E3A1',
        teal = '#94E2D5',
        sky = '#89DCEB',
        sapphire = '#74C7EC',
        blue = '#89B4FA',
        lavender = '#B4BEFE',
        text = '#CDD6F4',
        subtext1 = '#BAC2DE',
        subtext0 = '#A6ADC8',
        overlay2 = '#9399B2',
        overlay1 = '#7F849C',
        overlay0 = '#6C7086',
        surface2 = '#585B70',
        surface1 = '#45475A',
        surface0 = '#313244',
        base = '#1E1E2E',
        mantle = '#181825',
        crust = '#11111B',
    }

    return catppuccin(c)
end

themes['Catppuccin Latte'] = function()
    local c = {
        rosewater = '#DC8A78',
        flamingo = '#DD7878',
        pink = '#EA76CB',
        mauve = '#8839EF',
        red = '#D20F39',
        maroon = '#E64553',
        peach = '#FE640B',
        yellow = '#DF8E1D',
        green = '#40A02B',
        teal = '#179299',
        sky = '#04A5E5',
        sapphire = '#209FB5',
        blue = '#1E66F5',
        lavender = '#7287FD',
        text = '#4C4F69',
        subtext1 = '#5C5F77',
        subtext0 = '#6C6F85',
        overlay2 = '#7C7F93',
        overlay1 = '#8C8FA1',
        overlay0 = '#9CA0B0',
        surface2 = '#ACB0BE',
        surface1 = '#BCC0CC',
        surface0 = '#CCD0DA',
        base = '#EFF1F5',
        mantle = '#E6E9EF',
        crust = '#DCE0E8',
    }

    return catppuccin(c)
end

return function(name)
    local theme = assert(themes[name], 'unknown theme: ' .. name)()
    theme.scheme = name
    return theme
end
