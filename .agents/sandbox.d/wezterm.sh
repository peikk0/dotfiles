# shellcheck shell=bash
plugin_dir .local/share/wezterm/plugins
# where the mise hooks compile the wezterm terminfo
setenv TERMINFO_DIRS "$HOME/.local/share/terminfo:/usr/local/share/terminfo:/usr/share/terminfo"
