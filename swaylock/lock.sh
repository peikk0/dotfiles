#!/bin/sh
# Lock with the light or dark colours, as told by darkman. Arguments go to swaylock.
mode=$(darkman get | grep -x light || echo dark)
dir="${XDG_CONFIG_HOME:-$HOME/.config}/swaylock"

# swaylock has no include option: the theme is the config file, the rest are options
exec swaylock \
  --config "$dir/themes/$mode.conf" \
  --ignore-empty-password \
  --image "$dir/lock-bg-$mode" \
  --scaling fill \
  --show-failed-attempts \
  "$@"
