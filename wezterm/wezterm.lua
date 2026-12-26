local wezterm = require('wezterm')

local presentation = wezterm.plugin.require('https://gitlab.com/xarvex/presentation.wez')
local tabline = wezterm.plugin.require('https://github.com/michaelbrusegard/tabline.wez')

-- Colours are defined in theme.lua
-- wezterm reloads the config when the appearance changes. wezterm.gui is missing in the mux server.
local system_appearance = wezterm.gui and wezterm.gui.get_appearance() or 'Dark'
-- theme_mode is set with Leader D to override the system, nil follows it
local appearance = tostring(wezterm.GLOBAL.theme_mode or system_appearance)
local theme = require('theme')(appearance:find('Light') and 'Catppuccin Latte' or 'Catppuccin Mocha')

-- Convert a '#RRGGBB' colour to an 'rgba(r,g,b,a)' string
local function with_alpha(hex, alpha)
    local r, g, b = hex:match('#(%x%x)(%x%x)(%x%x)')
    return string.format('rgba(%d,%d,%d,%s)', tonumber(r, 16), tonumber(g, 16), tonumber(b, 16), alpha)
end

-- Fonts

-- Always on
local monaspace_features = {
    'calt', -- texture healing
    'cv01=2', -- 0 alternates (1: plain, 2: slash, 3: reverse slash, 4: cut-out slash)
    'cv02', -- 1 alternate (no serif)
    -- 'cv10', -- l i alternates (Neon, Argon, Xenon, Radon))
    -- 'cv11', -- j f r t alternates (Neon, Argon)
    -- 'cv12', -- Bulgarian Cyrillic alternates
    -- 'cv13', -- Serbian Cyrillic alternates
    -- 'cv33', -- ∊ □ ○ alternates
}

-- Ligatures, toggled with Leader L
local monaspace_ligatures = {
    'case', -- :0 :A ¡0 ¡A (vertical alignment for : and ¡)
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

-- Monaspace feature list for the current ligature state
local function active_monaspace_features()
    local features = {}
    for _, feature in ipairs(monaspace_features) do
        table.insert(features, feature)
    end
    if wezterm.GLOBAL.ligatures_off then
        table.insert(features, 'liga=0')
    else
        for _, feature in ipairs(monaspace_ligatures) do
            table.insert(features, feature)
        end
    end
    return features
end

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
        harfbuzz_features = active_monaspace_features(),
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

-- Open local file:// links in a new pane to the right: text files in nvim, directories in yazi.
-- Returning nothing leaves the link to the default opener (xdg-open / open).
wezterm.on('open-uri', function(window, pane, uri)
    if not uri:find('^file:') then
        return
    end

    local url = wezterm.url.parse(uri)
    if not url then
        return
    end

    local function short_name(host)
        return (host or ''):lower():match('^[^.]*')
    end
    local host = short_name(url.host)
    if host ~= '' and host ~= 'localhost' and host ~= short_name(wezterm.hostname()) then
        return
    end

    -- `file` exits 0 even for missing files, so check its output
    local ok, mime = wezterm.run_child_process({ 'file', '--brief', '--dereference', '--mime', url.file_path })
    if not ok then
        return
    end

    local program
    local line
    if mime:find('^inode/directory') then
        program = 'yazi'
    elseif mime:find('^inode/x%-empty') or (mime:find('charset=') and not mime:find('charset=binary')) then
        program = 'nvim'
        line = url.fragment and url.fragment:match('^%d+')
    else
        return
    end

    local args = { program }
    if wezterm.target_triple:find('apple') then
        -- GUI apps on macOS lack the shell PATH, so go through a login shell
        args = { '/bin/sh', '-lc', 'exec ' .. program .. ' "$@"', 'sh' }
    end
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

-- wezterm doesn't report appearance changes to applications (mode 2031), so do it for those known to
-- understand the report: they then query the new colours. Local panes only.
-- https://github.com/wezterm/wezterm/issues/6454
local appearance_subscribers = { fish = true, nvim = true, opencode = true, tmux = true, yazi = true }

wezterm.on('window-config-reloaded', function(window)
    local current = tostring(wezterm.GLOBAL.theme_mode or window:get_appearance())
    local key = 'appearance_' .. window:window_id()
    if wezterm.GLOBAL[key] == current then
        return
    end
    wezterm.GLOBAL[key] = current

    local report = current:find('Light') and '\x1b[?997;2n' or '\x1b[?997;1n'
    for _, tab in ipairs(window:mux_window():tabs()) do
        for _, pane in ipairs(tab:panes()) do
            local process = (pane:get_foreground_process_name() or ''):match('[^/]*$')
            if appearance_subscribers[process] then
                pane:send_text(report)
            end
        end
    end
end)

-- Tab titles without backgrounds: number, separator, title
wezterm.on('format-tab-title', function(tab, _, _, config, hover, max_width)
    -- Hide the tabs while presenting (the status bars stay)
    if presenting[tab.window_id] then
        return {}
    end

    local fg = tab.is_active and theme.TabActive or hover and theme.TabHover or theme.TabInactive

    -- Zoomed pane: show the zoom icon after the title, and recolour the tab if active
    local zoom_suffix = ''
    if tab.active_pane.is_zoomed then
        fg = tab.is_active and theme.TabActiveZoomed or fg
        zoom_suffix = ' ' .. wezterm.nerdfonts.oct_zoom_in .. ' '
    end

    local title = tab.tab_title
    if not title or #title == 0 then
        title = tab.active_pane.title
    end
    -- Truncate the title so the tab fits max_width, leaving room for the
    -- number, the separator, the trailing space and the zoom suffix
    local number = ' ' .. tostring(tab.tab_index + 1) .. '│'
    local width = math.max(max_width - wezterm.column_width(number) - 1 - wezterm.column_width(zoom_suffix), 1)
    if wezterm.column_width(title) > width then
        title = wezterm.truncate_right(title, width - 1) .. '…'
    end

    return {
        { Attribute = { Intensity = tab.is_active and 'Bold' or 'Normal' } },
        { Background = { Color = config.colors.tab_bar.background } },
        { Foreground = { Color = fg } },
        { Text = number .. title .. zoom_suffix .. ' ' },
    }
end)

-- Cycle between following the system and forcing light or dark, the one unlike the system first so that
-- the first press is visible
local function cycle_theme_mode(window)
    local system = window:get_appearance():find('Light') and 'Light' or 'Dark'
    local other = system == 'Light' and 'Dark' or 'Light'
    local mode = wezterm.GLOBAL.theme_mode
    if not mode then
        wezterm.GLOBAL.theme_mode = other
    elseif mode ~= system then
        wezterm.GLOBAL.theme_mode = system
    else
        wezterm.GLOBAL.theme_mode = nil
    end
    window:toast_notification('wezterm', 'Theme: ' .. (wezterm.GLOBAL.theme_mode or 'system'), nil, 2000)
    wezterm.reload_configuration()
end

-- Build the config
local config = wezterm.config_builder()

-- General
config.audible_bell = 'Disabled'
config.check_for_updates = false
config.mux_enable_ssh_agent = false
config.default_cursor_style = 'BlinkingUnderline'
config.enable_kitty_keyboard = false
config.enable_wayland = true
config.front_end = 'WebGpu'
config.term = 'wezterm'

-- Window
config.adjust_window_size_when_changing_font_size = false
config.initial_cols = 160
config.initial_rows = 48
config.macos_window_background_blur = 25
-- Missing from wezterm-types
---@diagnostic disable-next-line: inject-field
config.wayland_window_background_blur = true
config.window_background_opacity = 0.85
config.window_decorations = 'RESIZE'
config.window_frame = {
    font = font_with_fallbacks(fonts.regular, 'Regular'),
    font_size = font_size,

    active_titlebar_bg = theme.TitlebarBackground,
    active_titlebar_fg = theme.TitlebarActive,
    inactive_titlebar_bg = theme.TitlebarBackground,
    inactive_titlebar_fg = theme.TitlebarInactive,

    border_left_width = 0,
    border_right_width = 0,
    border_bottom_height = 0,
    border_top_height = 0,
}
config.window_padding = { left = '1cell', right = '1cell', top = '1cell', bottom = '1cell' }
-- Split leftover pixels evenly around the terminal content
config.window_content_alignment = { horizontal = 'Center', vertical = 'Center' }

-- Colours
config.color_scheme = theme.scheme
config.colors = {
    indexed = theme.Indexed,
    compose_cursor = theme.ComposeCursor,
    copy_mode_active_highlight_bg = { Color = theme.CopyMatchActiveBackground },
    copy_mode_active_highlight_fg = { Color = theme.CopyMatchActiveText },
    copy_mode_inactive_highlight_bg = { Color = theme.CopyMatchInactiveBackground },
    copy_mode_inactive_highlight_fg = { Color = theme.CopyMatchInactiveText },
    input_selector_label_bg = { Color = theme.LabelBackground },
    input_selector_label_fg = { Color = theme.LabelText },
    launcher_label_bg = { Color = theme.LabelBackground },
    launcher_label_fg = { Color = theme.LabelText },
    quick_select_label_bg = { Color = theme.QuickSelectLabelBackground },
    quick_select_label_fg = { Color = theme.QuickSelectLabelText },
    quick_select_match_bg = { Color = theme.QuickSelectMatchBackground },
    quick_select_match_fg = { Color = theme.QuickSelectMatchText },
    tab_bar = {
        -- Same translucency as the window
        background = with_alpha(theme.BarBackground, config.window_background_opacity),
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
-- For fonts without their own feature list, leaving wezterm's defaults when ligatures are on
if wezterm.GLOBAL.ligatures_off then
    config.harfbuzz_features = { 'calt=0', 'clig=0', 'liga=0' }
end

-- Tab bar
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = false
config.switch_to_last_active_tab_when_closing_tab = true
config.tab_bar_at_bottom = true
config.tab_max_width = 32
config.use_fancy_tab_bar = false

-- Command palette
config.command_palette_bg_color = theme.PaletteBackground
config.command_palette_fg_color = theme.PaletteText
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
        { key = 't', mods = 'LEADER', action = act.ShowLauncherArgs({ flags = 'FUZZY|TABS' }) },
        { key = 'x', mods = 'LEADER', action = act.CloseCurrentPane({ confirm = true }) },
        { key = 'z', mods = 'LEADER', action = act.TogglePaneZoomState },
        {
            key = 'L',
            mods = 'LEADER|SHIFT',
            action = wezterm.action_callback(function(window)
                wezterm.GLOBAL.ligatures_off = not wezterm.GLOBAL.ligatures_off
                window:toast_notification(
                    'wezterm',
                    wezterm.GLOBAL.ligatures_off and 'Ligatures off' or 'Ligatures on',
                    nil,
                    2000
                )
                wezterm.reload_configuration()
            end),
        },
        { key = 'D', mods = 'LEADER|SHIFT', action = wezterm.action_callback(cycle_theme_mode) },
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
-- No backgrounds on the status sections: the mode takes the mode colour,
-- the workspace keeps the same colour in every mode
local function status_colors(mode_colour)
    local bar_bg = config.colors.tab_bar.background
    return {
        a = { bg = bar_bg, fg = mode_colour },
        b = { bg = bar_bg, fg = theme.BarWorkspace },
        c = { bg = bar_bg },
    }
end

-- Show a PREFIX mode while the leader key is pending
local mode = require('tabline.components.window.mode')
local key_table_mode = mode.get
mode.get = function(window)
    local current = key_table_mode(window)
    if current == 'normal_mode' and window:leader_is_active() then
        return 'prefix_mode'
    end
    return current
end

tabline.setup({
    extensions = { 'presentation' },
    options = {
        component_separators = { left = '', right = '' },
        section_separators = { left = '', right = '' },
        tabs_enabled = false,
        theme = config.color_scheme,
        theme_overrides = {
            copy_mode = status_colors(theme.BarModeCopy),
            normal_mode = status_colors(theme.BarModeNormal),
            search_mode = status_colors(theme.BarModeSearch),
            prefix_mode = status_colors(theme.BarModePrefix),
        },
    },
    sections = {
        tabline_a = { { 'mode', icon = wezterm.nerdfonts.oct_terminal, padding = { left = 2, right = 1 } } },
        tabline_b = { { 'workspace', icon = wezterm.nerdfonts.md_view_dashboard } },
        tabline_c = {},
        tabline_x = {},
        tabline_y = {},
        tabline_z = {},
    },
})

-- Presentation extension: upper case label like the other modes, and colour only its text
local presentation_tabline = require('tabline.extensions.presentation')[1]
presentation_tabline.sections.tabline_a = { '  ' .. wezterm.nerdfonts.md_presentation_play .. ' PRESENTING ' }
presentation_tabline.sections.tabline_b = { { 'workspace', icon = wezterm.nerdfonts.md_view_dashboard } }
presentation_tabline.theme = { a = { fg = theme.BarPresenting } }

return config
