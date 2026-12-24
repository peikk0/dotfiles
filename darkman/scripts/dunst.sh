#!/bin/sh
# Run by darkman with "light" or "dark". dunstrc is dark, light mode adds a drop-in which overrides it
dir="${XDG_CONFIG_HOME:-$HOME/.config}/dunst"

case "$1" in
  light)
    mkdir -p "$dir/dunstrc.d"
    ln -sfn ../themes/light.conf "$dir/dunstrc.d/theme.conf"
    ;;
  dark) rm -f "$dir/dunstrc.d/theme.conf" ;;
  *) exit 1 ;;
esac

# a dunst which is not running reads the config when it starts
if pgrep -x dunst >/dev/null; then
  dunstctl reload
fi
