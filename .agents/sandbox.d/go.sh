# shellcheck shell=bash
# the tools go.nvim installs in GOPATH
setenv GOPATH "$HOME/.local/share/go"
path_add .local/share/go/bin
scratch_dir .local/share/go
# spares compiling the standard library on every run
scratch_dir .cache/go-build
