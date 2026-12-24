-- Themes are indexed by name, which must also be a built-in wezterm color scheme.
-- Each theme sets every role itself. Colour names are private to the theme.
local themes = {}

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

    return {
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

return function(name)
    local theme = assert(themes[name], 'unknown theme: ' .. name)()
    theme.scheme = name
    return theme
end
