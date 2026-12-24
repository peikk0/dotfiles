function k9s --wraps k9s --description 'k9s with exact colours'
    # With TERM=wezterm, k9s rounds colours to the 256 palette, where wezterm/theme.lua remaps 16 to 31
    set -lx TERM $TERM
    test "$TERM" = wezterm; and set TERM xterm-256color

    command k9s $argv
end
