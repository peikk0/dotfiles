# shellcheck shell=bash
copy_live nvim/lazy-lock.json
plugin_dir .local/share/nvim/lazy
plugin_dir .local/share/nvim/site
# without its caches, lazy.nvim would rebuild them from scratch
scratch_dir .local/state/nvim/lazy
