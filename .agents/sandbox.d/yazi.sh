# shellcheck shell=bash
# the plugins installed by ya
copy_live yazi/package.toml
copy_live yazi/plugins
plugin_dir .cache/yazi/packages
# the plugins are already copied: no run fetches from upstream unasked
stub ya
