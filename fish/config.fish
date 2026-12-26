# {{{ Basics

# No greeting
set fish_greeting

# Catppuccin Mocha theme, its light variant is Latte: fish picks one from the terminal background
fish_config theme choose catppuccin-mocha-nvim

# Ensure sane default umask
umask 0022

# Grab OS name for later
set -l os (uname -s)

# }}}

# {{{ Environment

# XDG

set -q XDG_CACHE_HOME; or set -gx XDG_CACHE_HOME {$HOME}/.cache
set -q XDG_CONFIG_HOME; or set -gx XDG_CONFIG_HOME {$HOME}/.config
set -q XDG_DATA_HOME; or set -gx XDG_DATA_HOME {$HOME}/.local/share
set -q XDG_STATE_HOME; or set -gx XDG_STATE_HOME {$HOME}/.local/state

# Default path

test $os = Darwin; or set -gx PATH /usr/local/bin /usr/local/sbin /usr/bin /bin /usr/sbin /sbin

# Homebrew

if test -x /opt/homebrew/bin/brew || test -x /usr/local/bin/brew
    if test -x /opt/homebrew/bin/brew
        set -gx HOMEBREW_PREFIX /opt/homebrew
    else if test -x /usr/local/bin/brew
        set -gx HOMEBREW_PREFIX /usr/local
    end
    set -gx HOMEBREW_CELLAR $HOMEBREW_PREFIX/Cellar
    set -gx HOMEBREW_REPOSITORY $HOMEBREW_PREFIX/Homebrew
    set -gx MANPATH $HOMEBREW_PREFIX/share/man $MANPATH
    set -gx INFOPATH $HOMEBREW_PREFIX/share/info $INFOPATH
    fish_add_path --move --path $HOMEBREW_PREFIX/bin $HOMEBREW_PREFIX/sbin
end

# Locale

set -gx LOCALE 'en_NZ.UTF-8'
set -gx LANG $LOCALE
set -gx LC_COLLATE $LOCALE
set -gx LC_CTYPE $LOCALE
set -gx LC_MESSAGES $LOCALE
set -gx LC_MONETARY $LOCALE
set -gx LC_NUMERIC $LOCALE
set -gx LC_TIME $LOCALE
set -gx MM_CHARSET UTF-8

# ncurses / terminfo

set -gx TERMINFO_DIRS $XDG_DATA_HOME/terminfo:/usr/local/share/terminfo:/usr/share/terminfo

# Default editor

if command -qv nvim
    set -gx EDITOR nvim
    set -gx VISUAL nvim
else if command -qv vim
    set -gx EDITOR vim
    set -gx VISUAL vim
else
    set -gx EDITOR vi
    set -gx VISUAL vi
end

# Pager

set -gx PAGER more
if command -qv less
    set -gx PAGER less
    set -gx LESS '-i -M -R --shift 5'
    mkdir -p $XDG_STATE_HOME/less
    set -gx LESSHISTFILE $XDG_STATE_HOME/less/history
    if command -qv lesspipe.sh
        set -gx LESSOPEN '|lesspipe.sh %s'
        command -qv bat; and set -gx LESSCOLORIZER bat
    else if command -qv lesspipe
        set -gx LESSOPEN '|lesspipe %s'
        set -gx LESSCLOSE 'lesspipe %s %s'
    end
end

# Ansible

set -gx ANSIBLE_HOME $XDG_CONFIG_HOME/ansible
set -gx ANSIBLE_CONFIG $ANSIBLE_HOME/ansible.cfg
set -gx ANSIBLE_GALAXY_CACHE_DIR $XDG_CACHE_HOME/ansible/galaxy_cache

# AWS

set -gx AWS_CONFIG_FILE $XDG_CONFIG_HOME/aws/config
set -gx AWS_SHARED_CREDENTIALS_FILE $XDG_CONFIG_HOME/aws/credentials

# Bat

if command -qv bat
    set -gx MANPAGER "sh -c 'col -bx | bat -l man --paging=always --plain'"
    set -gx MANROFFOPT -c
end

# Claude

set -gx CLAUDE_CONFIG_DIR $XDG_CONFIG_HOME/claude

# Docker

set -gx DOCKER_CONFIG $XDG_CONFIG_HOME/docker

# du

set -gx BLOCKSIZE K

# Gem

# one directory per Ruby version, none before the first user install
set -l gem_bins $XDG_DATA_HOME/gem/ruby/*/bin
set -q gem_bins[1]; and fish_add_path --move --path $gem_bins

# GnuPG

set -gx GNUPGHOME $XDG_CONFIG_HOME/gnupg
set -gx GPG_TTY (tty)

# Go

set -gx GOPATH $XDG_DATA_HOME/go
fish_add_path --move --path $GOPATH/bin

# Google Cloud SDK

for gcloud_path in \
    $HOME/.local/opt/google-cloud-sdk \
    /usr/local/google-cloud-sdk \
    /usr/lib/google-cloud-sdk \
    /opt/google-cloud-sdk \
    $HOMEBREW_PREFIX/Caskroom/google-cloud-sdk/latest/google-cloud-sdk

    test -d $gcloud_path; and fish_add_path --move --path $gcloud_path/bin; and break
end

set -gx CLOUDSDK_PYTHON_SITEPACKAGES 1 # For loading the optional Numpy dependency
set -gx USE_GKE_GCLOUD_AUTH_PLUGIN True # For kubectl with GKE

# Kubernetes

set -gx KUBECACHEDIR $XDG_CACHE_HOME/kube
set -gx KUBECONFIG $XDG_CONFIG_HOME/kube/config
set -gx KUBERC $XDG_CONFIG_HOME/kube/kuberc

# lima

set -gx LIMA_HOME $XDG_DATA_HOME/lima

# npm

set -gx NPM_CONFIG_USERCONFIG $XDG_CONFIG_HOME/npm/npmrc
fish_add_path --move --path $XDG_DATA_HOME/npm/bin

# PostgreSQL

set -gx PSQLRC $XDG_CONFIG_HOME/postgresql/psqlrc

# ripgrep

set -gx RIPGREP_CONFIG_PATH $XDG_CONFIG_HOME/ripgrep/config

# Ruby / Bundler

set -gx BUNDLE_USER_HOME $XDG_CONFIG_HOME/bundle
set -gx BUNDLE_USER_CACHE $XDG_CACHE_HOME/bundle

# Rust

set -gx CARGO_HOME $XDG_DATA_HOME/cargo
set -gx RUSTUP_HOME $XDG_DATA_HOME/rustup

fish_add_path --move --path $CARGO_HOME/bin /usr/lib/rustup/bin $HOMEBREW_PREFIX/opt/rustup/bin

# sh

set -gx ENV $XDG_CONFIG_HOME/sh/profile

# Terraform
set -gx CHECKPOINT_DISABLE true
set -gx TF_CLI_CONFIG_FILE $XDG_CONFIG_HOME/terraform/terraformrc

# TFLint
set -gx TFLINT_PLUGIN_DIR $XDG_CACHE_HOME/tflint/plugins

# Vault
set -gx VAULT_CONFIG $XDG_CONFIG_HOME/vault/config

# Wget

set -gx WGETRC $XDG_CONFIG_HOME/wget/wgetrc

# Mise

# after the PATH setup above, which would otherwise override it
if command -qv mise
    mise activate fish | source
end

# Local path

# last, to stay ahead of the mise tools
fish_add_path --move --path $HOME/.local/bin

# }}}

# {{{ Abbreviations / Aliases

if status is-interactive

    # ls / eza

    # eza looks elsewhere for theme.yml on macOS
    set -gx EZA_CONFIG_DIR $XDG_CONFIG_HOME/eza

    if test -r $XDG_CONFIG_HOME/dircolors/catppuccin
        set -gx LS_COLORS (string match -v '#*' <$XDG_CONFIG_HOME/dircolors/catppuccin | string join :)
    end

    switch $os
        case FreeBSD Darwin
            set -gx LSCOLORS exgxfxcxcxdxdxhbadacec
            alias ls='ls -G'
            if test $os = FreeBSD
                alias ll="ls -h -l -D '%F %T'"
            else
                alias ll='ls -h -l -T'
            end
        case Linux
            alias ls='ls --color=auto -N'
            alias ll="ls -h -l --time-style='+%F %T'"
    end

    if command -qv eza
        alias eza 'eza --group-directories-first --hyperlink --icons=auto'
        alias ls eza
        alias ll 'eza -l -g --time-style=long-iso'
        alias l 'eza -F -a'
        alias la 'eza -aa'
    else
        alias l='ls -A -F'
        alias la='ls -a'
    end

    # bash

    alias bash='bash --init-file $XDG_CONFIG_HOME/bash/bashrc'

    # fd

    command -qv fd; and alias fd 'fd --hyperlink=auto'

    # git

    abbr -a g git
    abbr -a gp git pull
    abbr -a gpu git push --set-upstream
    abbr -a gf git fetch
    abbr -a gfp git fetch --prune

    # grep

    if command -qv bsdgrep
        alias grep='bsdgrep --color=auto'
    else
        alias grep='grep --color=auto'
    end
    alias egrep='grep -E'
    alias fgrep='grep -F'

    # homebrew

    command -qv brew; and alias bb='brew bundle --file $XDG_CONFIG_HOME/homebrew/Brewfile'

    # kubectl
    command -qv kubectl; and abbr -a k kubectl

    # ripgrep

    command -qv rg; and alias rgd='rg --json --context 2 $argv | delta'

    # tar

    command -qv bsdtar; and alias tar='bsdtar'

    # terraform

    command -qv terraform; and abbr -a tf terraform

    # vim

    if test $EDITOR = nvim
        abbr -a vi nvim
        abbr -a vim nvim
        abbr -a vimdiff nvim -d
    else if test $EDITOR = vim
        abbr -a vi vim
    end

end

# }}}

# {{{ Keybindings / Vi mode

if status is-interactive

    # Don't touch the default cursor
    function fish_vi_cursor
    end
    function __fish_vi_cursor
    end

    # Default VI keybindings
    fish_vi_key_bindings

    # Switch to normal mode with jj
    bind -M insert -m default jj cancel repaint-mode
    # Edit in vim with vv
    bind -M default vv edit_command_buffer

    set -g fish_sequence_key_delay_ms 200

end

# }}}

# {{{ Terminal title

if status is-interactive

    # https://fishshell.com/docs/current/cmds/fish_title.html

    function fish_title
        set -q argv[1]; or set argv " "
        # Looks like "~/d/fish ❯ git log"
        # or /e/apt ❯ 
        set title (fish_prompt_pwd_dir_length=1 prompt_pwd) (string shorten -m 40 "❯ $argv[1]")
        echo $title

        # Update screen/tmux title
        switch $TERM
            case 'screen*' 'tmux*'
                echo -ne "\\ek$title\\e\\" >/dev/tty
        end
    end

end

# }}}

# {{{ FZF

if command -qv fzf
    # its colours are indices into the terminal palette (see wezterm/theme.lua), so that they follow light and dark.
    # No comments in that file: the key bindings join its lines, a comment would hide what follows
    set -gx FZF_DEFAULT_OPTS_FILE $XDG_CONFIG_HOME/fzf/fzfrc

    test $os = Linux; and set -gx FORGIT_COPY_CMD wl-copy
    set -gx FORGIT_FZF_DEFAULT_OPTS "--popup border-native,center,80%,80% --prompt ' '"
    set -gx FORGIT_LOG_FORMAT (git config --get pretty.ol | string replace format: '')
    command -qv eza; and set -gx FORGIT_DIR_VIEW 'eza --tree --color=always --group-directories-first --icons=auto'

    if command -qv fd
        set -gx FZF_DEFAULT_COMMAND 'fd --type file --hidden --exclude .git --strip-cwd-prefix'
    else if command -qv rg
        set -gx FZF_DEFAULT_COMMAND 'rg --files --hidden --glob !.git'
    end

    if status is-interactive

        fzf --fish | source

        set -q FZF_DEFAULT_COMMAND; and set -g FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
        command -qv eza; and set -g FZF_ALT_C_OPTS "--preview 'eza -1 --color=always --group-directories-first --icons=auto {}'"

        if command -qv fd
            set -g FZF_CTRL_T_COMMAND "$FZF_CTRL_T_COMMAND --color=always"
            set -g FZF_CTRL_T_OPTS --ansi
            set -g FZF_ALT_C_COMMAND 'fd --type directory --hidden --exclude .git --strip-cwd-prefix --color=always'
            set -g FZF_ALT_C_OPTS "--ansi $FZF_ALT_C_OPTS"
        end

    end

end

# }}}

# {{{ Starship

if status is-interactive && command -qv starship

    # https://starship.rs/

    starship init fish | source
    # @fish-lsp-disable-next-line 7001
    enable_transience

end

# }}}

# {{{ Light and dark colours

if status is-interactive

    # For what doesn't follow the terminal by itself
    function __theme_colours --on-variable fish_terminal_color_theme
        set -l flavour mocha
        test "$fish_terminal_color_theme" = light; and set flavour latte

        # delta detects the background itself, but not when piped (previews), so name the section
        set -e DELTA_FEATURES
        test $flavour = latte; and set -gx DELTA_FEATURES light

        # starship cannot choose a palette itself: https://github.com/starship/starship/issues/5546
        set -l starship_config $XDG_CONFIG_HOME/starship/config.toml
        set -gx STARSHIP_CONFIG $starship_config
        if test $flavour = latte
            set -gx STARSHIP_CONFIG $XDG_CACHE_HOME/starship/light.toml
            if not test -e $STARSHIP_CONFIG; or test $starship_config -nt $STARSHIP_CONFIG
                mkdir -p $XDG_CACHE_HOME/starship
                sed 's/^palette = .*/palette = "catppuccin_latte"/' $starship_config >$STARSHIP_CONFIG
            end
        end

        # k9s/config.yaml has the Mocha skin
        set -e K9S_SKIN
        test $flavour = latte; and set -gx K9S_SKIN catppuccin-latte-transparent
    end
    __theme_colours

end

# }}}

# {{{ Zoxide

if status is-interactive && command -qv zoxide

    zoxide init fish | source

end

# }}}

# {{{ Local config

test -f $__fish_config_dir/local.fish; and source $__fish_config_dir/local.fish

# }}}

# vim:filetype=fish:tabstop=2:shiftwidth=2:fdm=marker:
