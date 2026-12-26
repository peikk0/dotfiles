# Install the plugins of fish_plugins on a machine that doesn't have them yet
# fisher itself comes from pacman or Homebrew
if status is-interactive; and functions -q fisher; and not test -e $__fish_config_dir/fisher_records
    fisher update
end
