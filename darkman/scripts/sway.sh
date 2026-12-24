#!/bin/sh
# Run by darkman on mode changes: sway picks its colours again when reloaded

# darkman may start before sway, so ask systemd for the socket
: "${SWAYSOCK:=$(systemctl --user show-environment | sed -n 's/^SWAYSOCK=//p')}"
export SWAYSOCK

# reload only when sway is running
if [ -S "$SWAYSOCK" ]; then
  swaymsg reload
fi
