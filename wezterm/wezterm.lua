local wezterm = require('wezterm')

local presentation = wezterm.plugin.require('https://gitlab.com/xarvex/presentation.wez')
local tabline = wezterm.plugin.require('https://github.com/michaelbrusegard/tabline.wez')

-- Catppuccin Mocha palette
local mocha = {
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

-- Convert a '#RRGGBB' colour to an 'rgba(r,g,b,a)' string
local function with_alpha(hex, alpha)
    local r, g, b = hex:match('#(%x%x)(%x%x)(%x%x)')
    return string.format('rgba(%d,%d,%d,%s)', tonumber(r, 16), tonumber(g, 16), tonumber(b, 16), alpha)
end

-- Fonts
local monaspace_ligatures = {
    'calt', -- texture healing
    'case', -- :0 :A ¡0 ¡A (vertical alignment for : and ¡)
    'cv01=2', -- 0 alternates (1: plain, 2: slash, 3: reverse slash, 4: cut-out slash)
    'cv02', -- 1 alternate (no serif)
    -- 'cv10', -- l i alternates (Neon, Argon, Xenon, Radon))
    -- 'cv11', -- j f r t alternates (Neon, Argon)
    -- 'cv30', -- * vertically aligned closer to the top of the space
    -- 'cv31', -- * 6-pointed asterisk
    'cv32', -- >= <= angled lower line
    -- 'cv60', -- forces the <= pair to render in a fashion that matches => instead of swapping for ≤
    -- 'cv61', -- enables the optional closed square ligature for []
    -- 'cv62', -- @_
    'liga', -- ... /// // !! || ;; ;;;
    'ss01', -- === !== =!= =/= /== /= #= == != ~~ =~ !~ ~- -~ &=
    'ss02', -- >= <=
    'ss03', -- <--> <-> <!-- <-- --> <- -> <~> <~~ ~~> <~ ~>
    'ss04', -- </ /> </> <>
    -- 'ss05', -- [| |] /\ \/ |> <| <|> {| |}
    'ss06', -- ### +++ &&& ___ ‗‗‗ ====
    'ss07', -- -:- =:= :>: :<: ::> <:: :: :::
    'ss08', -- ..= ..- ..< .= .-
    'ss09', -- <=> <<= =>> =<< >>= => << >>
    'ss10', -- #[ #(
}

local font_size = 11.0

local fonts = {
    regular = 'MonaspiceAr NF',
    fallback = 'Monaspice Argon',
    emoji = { 'Apple Color Emoji', 'Noto Color Emoji' },
}

-- Font attributes for one family, with the Monaspace features enabled
local function font_attributes(family, weight, italic)
    return {
        family = family,
        weight = weight,
        italic = italic or false,
        harfbuzz_features = monaspace_ligatures,
    }
end

-- Font stack: primary family, then the fallback family, then the emoji fonts
local function font_with_fallbacks(primary, weight, italic)
    return wezterm.font_with_fallback({
        font_attributes(primary, weight, italic),
        font_attributes(fonts.fallback, weight, italic),
        table.unpack(fonts.emoji),
    })
end

-- Maximise on startup
wezterm.on('gui-startup', function(cmd)
    local _, _, window = wezterm.mux.spawn_window(cmd or {})
    window:gui_window():maximize()
end)

-- Open local text files from file:// links in nvim, in a new pane to the right.
-- Returning nothing leaves the link to the default opener (xdg-open / open).
wezterm.on('open-uri', function(window, pane, uri)
    if not uri:find('^file:') then
        return
    end

    local url = wezterm.url.parse(uri)
    local function short_name(host)
        return (host or ''):lower():match('^[^.]*')
    end
    local host = short_name(url.host)
    if host ~= '' and host ~= 'localhost' and host ~= short_name(wezterm.hostname()) then
        return
    end

    -- `file` exits 0 even for missing files, so check its output
    local ok, mime = wezterm.run_child_process({ 'file', '--brief', '--dereference', '--mime', url.file_path })
    local is_empty = ok and mime:find('^inode/x%-empty')
    local is_text = ok and mime:find('charset=') and not mime:find('charset=binary')
    if not (is_empty or is_text) then
        return
    end

    local args = { 'nvim' }
    if wezterm.target_triple:find('apple') then
        -- GUI apps on macOS lack the shell PATH, so go through a login shell
        args = { '/bin/sh', '-lc', 'exec nvim "$@"', 'sh' }
    end
    local line = url.fragment and url.fragment:match('^%d+')
    if line then
        table.insert(args, '+' .. line)
    end
    table.insert(args, url.file_path)

    window:perform_action(wezterm.action.SplitHorizontal({ args = args }), pane)
    return false
end)

-- Windows currently in presentation mode, keyed by window id
local presenting = {}

wezterm.on('xarvex.presentation.activate', function(window)
    presenting[window:window_id()] = true
end)

wezterm.on('xarvex.presentation.deactivate', function(window)
    presenting[window:window_id()] = nil
end)

-- Tab titles styled like the tmux catppuccin "rounded" window status
-- https://github.com/catppuccin/tmux
wezterm.on('format-tab-title', function(tab, _, _, config, hover, max_width)
    -- Hide the tabs while presenting (the status bars stay)
    if presenting[tab.window_id] then
        return {}
    end

    local tab_bar = config.colors.tab_bar
    local bar_bg = tab_bar.background
    local number_colors = tab.is_active and tab_bar.active_tab or tab_bar.inactive_tab
    local number_bg, number_fg = number_colors.bg_color, number_colors.fg_color
    local text_fg = mocha.text
    local text_bg = tab.is_active and mocha.surface1 or mocha.surface0

    -- Hovered inactive tab
    if hover and not tab.is_active then
        text_fg = mocha.pink
        text_bg = mocha.surface1
    end

    -- Zoomed pane: highlight the number and show the zoom icon after the title
    local zoom_icon = wezterm.nerdfonts.oct_zoom_in
    local zoom_suffix = ''
    if tab.active_pane.is_zoomed then
        number_bg = mocha.peach
        zoom_suffix = ' ' .. zoom_icon .. ' '
    end

    local title = tab.tab_title
    if not title or #title == 0 then
        title = tab.active_pane.title
    end
    -- Columns used by everything except the title, so the title can be truncated to fit max_width:
    --   6 for the pill: left cap, number, space after number, space before title, right cap, gap to next tab
    --   1 for the left padding before the first tab
    --   the width of the zoom suffix (space + icon + space), only when the pane is zoomed
    local first = tab.tab_index == 0
    local chrome = (first and 7 or 6) + wezterm.column_width(zoom_suffix)
    local width = math.max(max_width - chrome, 1)
    if wezterm.column_width(title) > width then
        title = wezterm.truncate_right(title, width - 1) .. '…'
    end
    title = title .. zoom_suffix

    local items = {}
    if first then
        -- left padding before the first tab
        table.insert(items, { Background = { Color = bar_bg } })
        table.insert(items, { Text = ' ' })
    end

    for _, item in ipairs({
        { Background = { Color = bar_bg } },
        { Foreground = { Color = number_bg } },
        { Text = wezterm.nerdfonts.ple_left_half_circle_thick },
        { Background = { Color = number_bg } },
        { Foreground = { Color = number_fg } },
        { Text = tostring(tab.tab_index + 1) .. ' ' },
        { Background = { Color = text_bg } },
        { Foreground = { Color = text_fg } },
        { Text = ' ' .. title },
        { Background = { Color = bar_bg } },
        { Foreground = { Color = text_bg } },
        { Text = wezterm.nerdfonts.ple_right_half_circle_thick },
        { Background = { Color = bar_bg } },
        { Text = ' ' },
    }) do
        table.insert(items, item)
    end

    return items
end)

-- Build the config
local config = wezterm.config_builder()

-- General
config.audible_bell = 'Disabled'
config.check_for_updates = false
config.default_cursor_style = 'BlinkingUnderline'
config.enable_kitty_keyboard = false
config.enable_wayland = true
config.term = 'wezterm'

-- Window
config.adjust_window_size_when_changing_font_size = false
config.macos_window_background_blur = 25
config.wayland_window_background_blur = true
config.window_background_opacity = 0.85
config.window_decorations = 'RESIZE'
config.window_frame = {
    font = font_with_fallbacks(fonts.regular, 'Regular'),
    font_size = font_size,

    active_titlebar_bg = mocha.base,
    active_titlebar_fg = mocha.blue,
    inactive_titlebar_bg = mocha.base,
    inactive_titlebar_fg = mocha.overlay0,

    border_left_width = '2px',
    border_right_width = '2px',
    border_bottom_height = '2px',
    border_top_height = '2px',
    border_left_color = mocha.base,
    border_right_color = mocha.base,
    border_bottom_color = mocha.base,
    border_top_color = mocha.base,
}
config.window_padding = {
    left = '0.5cell',
    right = '0.5cell',
    top = '0.5cell',
    bottom = '0.5cell',
}

-- Colours
config.color_scheme = 'Catppuccin Mocha'
config.colors = {
    compose_cursor = mocha.mauve,
    copy_mode_active_highlight_bg = { Color = mocha.peach },
    copy_mode_active_highlight_fg = { Color = mocha.crust },
    copy_mode_inactive_highlight_bg = { Color = mocha.surface2 },
    copy_mode_inactive_highlight_fg = { Color = mocha.text },
    input_selector_label_bg = { Color = mocha.surface1 },
    input_selector_label_fg = { Color = mocha.text },
    launcher_label_bg = { Color = mocha.surface1 },
    launcher_label_fg = { Color = mocha.text },
    quick_select_label_bg = { Color = mocha.peach },
    quick_select_label_fg = { Color = mocha.crust },
    quick_select_match_bg = { Color = mocha.surface1 },
    quick_select_match_fg = { Color = mocha.text },
    tab_bar = {
        -- Number block colours, read by the format-tab-title handler
        active_tab = { bg_color = mocha.mauve, fg_color = mocha.crust },
        inactive_tab = { bg_color = mocha.overlay2, fg_color = mocha.crust },
        -- Same translucency as the window, the tabs themselves stay opaque
        background = with_alpha(mocha.base, config.window_background_opacity),
    },
}

-- Fonts
config.allow_square_glyphs_to_overflow_width = 'WhenFollowedBySpace'
config.custom_block_glyphs = true
config.font = font_with_fallbacks(fonts.regular, 'Regular')
config.font_rules = {
    {
        intensity = 'Bold',
        font = font_with_fallbacks(fonts.regular, 'Bold'),
    },
    {
        italic = true,
        font = font_with_fallbacks(fonts.regular, 'Regular', true),
    },
}
config.font_size = font_size

-- Tab bar
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = false
config.switch_to_last_active_tab_when_closing_tab = true
config.tab_bar_at_bottom = false
config.tab_max_width = 32
config.use_fancy_tab_bar = false

-- Command palette
config.command_palette_bg_color = mocha.surface0
config.command_palette_fg_color = mocha.text
config.command_palette_font_size = font_size
config.command_palette_rows = 10

-- Keys
config.keys = (function()
    local act = wezterm.action
    local keys = {
        {
            key = 'Enter',
            mods = 'ALT',
            action = act.DisableDefaultAssignment,
        },
        {
            key = 'f',
            mods = 'CTRL|CMD',
            action = act.ToggleFullScreen,
        },
        -- Scroll by half pages
        { key = 'PageUp', mods = 'SHIFT', action = act.ScrollByPage(-0.5) },
        { key = 'PageDown', mods = 'SHIFT', action = act.ScrollByPage(0.5) },
        -- Leader bindings (tmux-like, vim-style)
        { key = 'a', mods = 'LEADER', action = act.SendKey({ key = 'a', mods = 'CTRL' }) },
        { key = 's', mods = 'LEADER', action = act.SplitVertical({ domain = 'CurrentPaneDomain' }) },
        { key = 'v', mods = 'LEADER', action = act.SplitHorizontal({ domain = 'CurrentPaneDomain' }) },
        { key = 'h', mods = 'LEADER', action = act.ActivatePaneDirection('Left') },
        { key = 'j', mods = 'LEADER', action = act.ActivatePaneDirection('Down') },
        { key = 'k', mods = 'LEADER', action = act.ActivatePaneDirection('Up') },
        { key = 'l', mods = 'LEADER', action = act.ActivatePaneDirection('Right') },
        { key = 'c', mods = 'LEADER', action = act.SpawnTab('CurrentPaneDomain') },
        { key = 'a', mods = 'LEADER|CTRL', action = act.ActivateLastTab },
        { key = 'n', mods = 'LEADER', action = act.ActivateTabRelative(1) },
        { key = 'p', mods = 'LEADER', action = act.ActivateTabRelative(-1) },
        { key = 'x', mods = 'LEADER', action = act.CloseCurrentPane({ confirm = true }) },
        { key = 'z', mods = 'LEADER', action = act.TogglePaneZoomState },
        { key = '{', mods = 'LEADER|SHIFT', action = act.RotatePanes('CounterClockwise') },
        { key = '}', mods = 'LEADER|SHIFT', action = act.RotatePanes('Clockwise') },
        { key = 'w', mods = 'LEADER', action = act.PaneSelect({ mode = 'SwapWithActive' }) },
        {
            key = '!',
            mods = 'LEADER|SHIFT',
            action = wezterm.action_callback(function(_, pane)
                local tab = pane:move_to_new_tab()
                tab:activate()
            end),
        },
        -- Workspaces
        { key = 'W', mods = 'LEADER|SHIFT', action = act.ShowLauncherArgs({ flags = 'FUZZY|WORKSPACES' }) },
        { key = '(', mods = 'LEADER|SHIFT', action = act.SwitchWorkspaceRelative(-1) },
        { key = ')', mods = 'LEADER|SHIFT', action = act.SwitchWorkspaceRelative(1) },
        {
            key = '`',
            mods = 'LEADER',
            action = act.PromptInputLine({
                description = 'New workspace name',
                action = wezterm.action_callback(function(window, pane, line)
                    if line and #line > 0 then
                        window:perform_action(act.SwitchToWorkspace({ name = line }), pane)
                    end
                end),
            }),
        },
        {
            key = '$',
            mods = 'LEADER|SHIFT',
            action = act.PromptInputLine({
                description = 'Rename workspace',
                action = wezterm.action_callback(function(_, _, line)
                    if line and #line > 0 then
                        wezterm.mux.rename_workspace(wezterm.mux.get_active_workspace(), line)
                    end
                end),
            }),
        },
        {
            key = 'u',
            mods = 'LEADER',
            action = wezterm.action_callback(function(window)
                wezterm.plugin.update_all()
                window:toast_notification('wezterm', 'Plugins updated', nil, 3000)
                wezterm.reload_configuration()
            end),
        },
    }
    for i = 1, 9 do
        table.insert(keys, { key = tostring(i), mods = 'LEADER', action = act.ActivateTab(i - 1) })
    end
    return keys
end)()
config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }

-- Mouse
config.mouse_bindings = {
    {
        event = { Up = { streak = 1, button = 'Left' } },
        mods = 'NONE',
        action = wezterm.action.CompleteSelectionOrOpenLinkAtMouseCursor('PrimarySelection'),
    },
}
config.swallow_mouse_click_on_pane_focus = true
config.swallow_mouse_click_on_window_focus = true

-- Hyperlinks
config.hyperlink_rules = (function()
    local rules = wezterm.default_hyperlink_rules()
    -- Match Markdown-style links: [text](URL) — capture URL without trailing `)`.
    table.insert(rules, 1, {
        regex = [=[\[[^]]*\]\((\w+://[^)\s]+)\)]=],
        format = '$1',
        highlight = 1,
    })
    -- Replace the default bare-URL rule so a trailing `)` is only kept
    -- when the URL itself contains a matching `(`. Prevents Markdown
    -- `(https://example.com/foo)` from including the closing paren.
    for i, rule in ipairs(rules) do
        if rule.regex == [=[\b\w+://\S+[)/a-zA-Z0-9-]+]=] then
            rules[i] = {
                regex = [=[\b\w+://[^\s()<>\[\]{}]+(?:\([^\s()<>\[\]{}]*\)[^\s()<>\[\]{}]*)*[/a-zA-Z0-9_%$+~#?&=@-]]=],
                format = '$0',
            }
            break
        end
    end
    return rules
end)()

-- Presentation plugin
presentation.apply_to_config(config, {
    font_size_multiplier = 2.0,
    font_weight = 'DemiBold',
})

-- Tabline plugin
tabline.setup({
    extensions = { 'presentation' },
    options = {
        components_separators = {
            left = wezterm.nerdfonts.ple_right_half_circle_thin,
            right = wezterm.nerdfonts.ple_left_half_circle_thin,
        },
        section_separators = {
            left = wezterm.nerdfonts.ple_right_half_circle_thick,
            right = wezterm.nerdfonts.ple_left_half_circle_thick,
        },
        tabs_enabled = false,
        theme = config.color_scheme,
        theme_overrides = {
            copy_mode = { c = { bg = config.colors.tab_bar.background } },
            normal_mode = { c = { bg = config.colors.tab_bar.background } },
            search_mode = { c = { bg = config.colors.tab_bar.background } },
        },
    },
    sections = {
        tabline_a = { 'mode' },
        tabline_b = { 'workspace' },
        tabline_c = {},
        tabline_x = {},
        tabline_y = { 'hostname' },
        tabline_z = { 'domain' },
    },
})

return config
