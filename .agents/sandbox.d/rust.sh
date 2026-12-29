# shellcheck shell=bash
setenv RUSTUP_HOME "$HOME/.local/share/rustup"
setenv CARGO_HOME "$HOME/.local/share/cargo"
ro_dir .local/share/rustup
ro_dir .local/share/cargo/bin
