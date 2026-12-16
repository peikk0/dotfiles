# This file hooks up shell integration for wezterm, based on
# /etc/profile.d/wezterm.sh. Semantic zones (OSC 133) and cwd (OSC 7) are
# handled natively by fish, so only the user vars are set here.
#
# Although wezterm is mentioned here, the sequences used are not wezterm
# specific and may provide the same functionality for other terminals.  Most
# terminals are good at ignoring OSC sequences that they don't understand, but
# if not there are some bypasses:
#
# WEZTERM_SHELL_SKIP_ALL - disables all
# WEZTERM_SHELL_SKIP_USER_VARS - disable user vars that capture information
#                                about running programs

# Shell integration is only useful in interactive sessions
status is-interactive; or return
test "$WEZTERM_SHELL_SKIP_ALL" = 1; and return
set -q WEZTERM_SHELL_SKIP_USER_VARS; and return
# Avoid terminals that don't like OSC sequences
contains -- "$TERM" linux dumb; and return
# The `base64` utility is required to encode the user var values
command -q base64; or return

# Encode on a single line, as GNU base64 wraps its output at 76 characters
function __wezterm_b64
    printf %s "$argv" | command base64 | string join ''
end

# This function emits an OSC 1337 sequence to set a user var
# associated with the current terminal pane.
# The value must already be base64 encoded.
function __wezterm_set_user_var -a name encoded
    if set -q TMUX
        # <https://github.com/tmux/tmux/wiki/FAQ#what-is-the-passthrough-escape-sequence-and-how-do-i-use-it>
        # Note that you ALSO need to add "set -g allow-passthrough on" to your tmux.conf
        printf '\ePtmux;\e\e]1337;SetUserVar=%s=%s\a\e\\' $name "$encoded"
    else
        printf '\e]1337;SetUserVar=%s=%s\a' $name "$encoded"
    end
end

# These don't change during the life of the shell, so encode them only once.
set -g __wezterm_user (__wezterm_b64 (id -un))
# You may set WEZTERM_HOSTNAME to a name you want to use instead of $hostname
set -l host $hostname
test -n "$WEZTERM_HOSTNAME"; and set host $WEZTERM_HOSTNAME
set -g __wezterm_host (__wezterm_b64 $host)
# Indicate whether this pane is running inside tmux or not
set -g __wezterm_in_tmux (__wezterm_b64 (set -q TMUX; and echo 1; or echo 0))

function __wezterm_user_vars_prompt --on-event fish_prompt
    __wezterm_set_user_var WEZTERM_PROG ''
    __wezterm_set_user_var WEZTERM_USER $__wezterm_user
    __wezterm_set_user_var WEZTERM_HOST $__wezterm_host
    __wezterm_set_user_var WEZTERM_IN_TMUX $__wezterm_in_tmux
end

function __wezterm_user_vars_preexec --on-event fish_preexec
    # Don't leak commands run in private mode or prefixed with a space
    set -q fish_private_mode; and return
    string match -q ' *' -- $argv[1]; and return
    # Tell wezterm the full command that is being run
    __wezterm_set_user_var WEZTERM_PROG (__wezterm_b64 $argv[1])
end
