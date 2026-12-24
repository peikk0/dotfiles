#!/bin/sh
# Run by darkman with "light" or "dark": switch the GTK theme to match
case "$1" in
    light) variant=Light scheme=prefer-light ;;
    dark)  variant=Dark  scheme=prefer-dark ;;
    *)     exit 1 ;;
esac

data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

# Print the path of a theme directory, e.g. find_dir themes/Catppuccin-Dark
find_dir() (
    IFS=:
    for base in "$data_home" ${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; do
        [ -d "$base/$1" ] && echo "$base/$1" && exit 0
    done
    exit 1
)

# Print a value from the GTK settings file, used when a variant is not installed
default() {
    sed -n "s/^$1 *= *//p" "$config_home/gtk-3.0/settings.ini"
}

gtk_theme="Catppuccin-$variant"
find_dir "themes/$gtk_theme" >/dev/null || gtk_theme=$(default gtk-theme-name)

icon_theme="Papirus-$variant"
find_dir "icons/$icon_theme" >/dev/null || icon_theme=$(default gtk-icon-theme-name)

interface=org.gnome.desktop.interface
gsettings set $interface color-scheme "$scheme"
gsettings set $interface gtk-theme "$gtk_theme"
gsettings set $interface icon-theme "$icon_theme"

# GTK4 and libadwaita apps read the user stylesheet, not gtk-theme
theme=$(find_dir "themes/$gtk_theme/gtk-4.0")
mkdir -p "$config_home/gtk-4.0"
for file in assets gtk.css gtk-dark.css; do
    link="$config_home/gtk-4.0/$file"
    # leave real files alone
    [ -e "$link" ] && [ ! -L "$link" ] && continue
    if [ -n "$theme" ] && [ -e "$theme/$file" ]; then
        ln -sfn "$theme/$file" "$link"
    else
        rm -f "$link"
    fi
done
