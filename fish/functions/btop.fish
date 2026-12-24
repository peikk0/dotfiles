function btop --wraps btop --description 'btop with light or dark theme matching the terminal'
    # themes is dark, the default, themes/light has themes of the same name
    set -l opts
    test "$fish_terminal_color_theme" = light
    and set opts --themes-dir $XDG_CONFIG_HOME/btop/themes/light

    command btop $opts $argv
end
