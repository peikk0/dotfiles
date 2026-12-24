#!/bin/sh
# Run fuzzel with the light or dark theme, as told by darkman. Arguments go to fuzzel.
mode=$(darkman get | grep -x light || echo dark)

exec fuzzel --config "${XDG_CONFIG_HOME:-$HOME/.config}/fuzzel/themes/$mode.ini" "$@"
