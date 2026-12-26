# shellcheck shell=sh

# {{{ XDG

: "${XDG_CACHE_HOME:=${HOME}/.cache}"
: "${XDG_CONFIG_HOME:=${HOME}/.config}"
: "${XDG_DATA_HOME:=${HOME}/.local/share}"
: "${XDG_STATE_HOME:=${HOME}/.local/state}"
export XDG_CACHE_HOME XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME

# }}}

# {{{ Path

# Prepend a directory to PATH if it exists, moving it to the front if already present
# (same as fish_add_path --move)
_path_prepend() {
  [ -d "$1" ] || return 0
  PATH=":${PATH}:"
  while case "${PATH}" in *":$1:"*) true ;; *) false ;; esac; do
    PATH="${PATH%%:"$1":*}:${PATH#*:"$1":}"
  done
  PATH="${PATH#:}"
  PATH="${PATH%:}"
  PATH="$1${PATH:+:${PATH}}"
}

if [ "$(uname -s)" != "Darwin" ]; then
  PATH="/usr/local/bin:/usr/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin"
fi

# OSX
if [ -x /usr/libexec/path_helper ]; then
  eval "$(/usr/libexec/path_helper -s)"
fi

# Homebrew
if [ -x /opt/homebrew/bin/brew ] || [ -x /usr/local/bin/brew ]; then
  if [ -x /opt/homebrew/bin/brew ]; then
    HOMEBREW_PREFIX="/opt/homebrew"
  elif [ -x /usr/local/bin/brew ]; then
    HOMEBREW_PREFIX="/usr/local"
  fi
  HOMEBREW_CELLAR="${HOMEBREW_PREFIX}/Cellar"
  HOMEBREW_REPOSITORY="${HOMEBREW_PREFIX}/Homebrew"
  PATH="${HOMEBREW_PREFIX}/bin:${HOMEBREW_PREFIX}/sbin${PATH+:$PATH}"
  # keg-only formulae
  PATH="${HOMEBREW_PREFIX}/opt/ffmpeg-full/bin:${HOMEBREW_PREFIX}/opt/imagemagick-full/bin:${PATH}"
  MANPATH="${HOMEBREW_PREFIX}/share/man${MANPATH+:$MANPATH}:"
  INFOPATH="${HOMEBREW_PREFIX}/share/info:${INFOPATH:-}"
  export HOMEBREW_PREFIX HOMEBREW_CELLAR HOMEBREW_REPOSITORY PATH MANPATH INFOPATH
fi

# }}}

# {{{ Locale

LOCALE="en_NZ.UTF-8"
LANG="${LOCALE}"
# LC_ALL="${LOCALE}"
LC_COLLATE="${LOCALE}"
LC_CTYPE="${LOCALE}"
LC_MESSAGES="${LOCALE}"
LC_MONETARY="${LOCALE}"
LC_NUMERIC="${LOCALE}"
LC_TIME="${LOCALE}"
MM_CHARSET="UTF-8"
export LANG LC_COLLATE LC_CTYPE LC_MESSAGES LC_MONETARY LC_NUMERIC LC_TIME MM_CHARSET

# }}}

# {{{ ncurses / terminfo

TERMINFO_DIRS="${XDG_DATA_HOME}/terminfo:/usr/local/share/terminfo:/usr/share/terminfo"
export TERMINFO_DIRS

# }}}

# {{{ Editor

if command -v nvim >/dev/null 2>&1; then
  EDITOR="nvim"
  VISUAL="nvim"
elif command -v vim >/dev/null 2>&1; then
  EDITOR="vim"
  VISUAL="vim"
else
  EDITOR="vi"
  VISUAL="vi"
fi
export EDITOR VISUAL

# }}}

# {{{ Pager

PAGER="more"
if command -v less >/dev/null 2>&1; then
  PAGER="less"
  LESS="-i -M -R --shift 5"
  mkdir -p "${XDG_STATE_HOME}/less"
  LESSHISTFILE="${XDG_STATE_HOME}/less/history"
  export LESS LESSHISTFILE
  if command -v lesspipe.sh >/dev/null 2>&1; then
    LESSOPEN='|lesspipe.sh %s'
    export LESSOPEN
    if command -v bat >/dev/null 2>&1; then
      LESSCOLORIZER='bat'
      export LESSCOLORIZER
    fi
  elif command -v lesspipe >/dev/null 2>&1; then
    LESSOPEN='|lesspipe %s'
    LESSCLOSE='lesspipe %s %s'
    export LESSOPEN LESSCLOSE
  fi
fi
export PAGER

# }}}

# {{{ Ansible

ANSIBLE_HOME="${XDG_CONFIG_HOME}/ansible"
ANSIBLE_CONFIG="${ANSIBLE_HOME}/ansible.cfg"
ANSIBLE_GALAXY_CACHE_DIR="${XDG_CACHE_HOME}/ansible/galaxy_cache"
export ANSIBLE_CONFIG ANSIBLE_HOME ANSIBLE_GALAXY_CACHE_DIR

# }}}

# {{{ AWS

AWS_CONFIG_FILE="${XDG_CONFIG_HOME}/aws/config"
AWS_SHARED_CREDENTIALS_FILE="${XDG_CONFIG_HOME}/aws/credentials"
export AWS_CONFIG_FILE AWS_SHARED_CREDENTIALS_FILE

# }}}

# {{{ Bat

if command -v bat >/dev/null 2>&1; then
  # shellcheck disable=SC2089
  MANPAGER="sh -c 'col -bx | bat -l man --paging=always --plain'"
  MANROFFOPT="-c"
  # shellcheck disable=SC2090
  export MANPAGER MANROFFOPT
fi

# }}}

# {{{ Claude

CLAUDE_CONFIG_DIR="${XDG_CONFIG_HOME}/claude"
export CLAUDE_CONFIG_DIR

# }}}

# {{{ Docker

DOCKER_CONFIG="${XDG_CONFIG_HOME}/docker"
export DOCKER_CONFIG

# }}}

# {{{ du

BLOCKSIZE="K"
export BLOCKSIZE

# }}}

# {{{ Gem

# one directory per Ruby version
for gem_bin in "${XDG_DATA_HOME}"/gem/ruby/*/bin; do
  _path_prepend "${gem_bin}"
done
unset gem_bin

# }}}

# {{{ GnuPG

GNUPGHOME="${XDG_CONFIG_HOME}/gnupg"
export GNUPGHOME
if [ -t 0 ]; then
  GPG_TTY="$(tty)"
  export GPG_TTY
fi

# }}}

# {{{ Go

GOPATH="${XDG_DATA_HOME}/go"
export GOPATH
_path_prepend "${GOPATH}/bin"

# }}}

# {{{ Google Cloud SDK

for gcloud_path in \
  "${HOME}/.local/opt/google-cloud-sdk" \
  /usr/local/google-cloud-sdk \
  /usr/lib/google-cloud-sdk \
  /opt/google-cloud-sdk \
  "${HOMEBREW_PREFIX:-}/Caskroom/google-cloud-sdk/latest/google-cloud-sdk"; do
  if [ -d "${gcloud_path}" ]; then
    _path_prepend "${gcloud_path}/bin"
    break
  fi
done
unset gcloud_path

CLOUDSDK_PYTHON_SITEPACKAGES=1  # For loading the optional Numpy dependency
USE_GKE_GCLOUD_AUTH_PLUGIN=True # For kubectl with GKE
export CLOUDSDK_PYTHON_SITEPACKAGES USE_GKE_GCLOUD_AUTH_PLUGIN

# }}}

# {{{ Kubernetes

KUBECACHEDIR="${XDG_CACHE_HOME}/kube"
KUBECONFIG="${XDG_CONFIG_HOME}/kube/config"
KUBERC="${XDG_CONFIG_HOME}/kube/kuberc"
export KUBECACHEDIR KUBECONFIG KUBERC

# }}}

# {{{ lima

LIMA_HOME="${XDG_DATA_HOME}/lima"
export LIMA_HOME

# }}}

# {{{ npm

NPM_CONFIG_USERCONFIG="${XDG_CONFIG_HOME}/npm/npmrc"
export NPM_CONFIG_USERCONFIG
_path_prepend "${XDG_DATA_HOME}/npm/bin"

# }}}

# {{{ PostgreSQL

PSQLRC="${XDG_CONFIG_HOME}/postgresql/psqlrc"
export PSQLRC

# }}}

# {{{ ripgrep

RIPGREP_CONFIG_PATH="${XDG_CONFIG_HOME}/ripgrep/config"
export RIPGREP_CONFIG_PATH

# }}}

# {{{ Ruby / Bundler

BUNDLE_USER_HOME="${XDG_CONFIG_HOME}/bundle"
BUNDLE_USER_CACHE="${XDG_CACHE_HOME}/bundle"
export BUNDLE_USER_HOME BUNDLE_USER_CACHE

# }}}

# {{{ Rust

CARGO_HOME="${XDG_DATA_HOME}/cargo"
RUSTUP_HOME="${XDG_DATA_HOME}/rustup"
export CARGO_HOME RUSTUP_HOME

# reverse order of fish_add_path, so cargo ends up first
_path_prepend "${CARGO_HOME}/bin"

# }}}

# {{{ sh

ENV="${XDG_CONFIG_HOME}/sh/profile"
export ENV

# }}}

# {{{ Terraform

CHECKPOINT_DISABLE=true
TF_CLI_CONFIG_FILE="${XDG_CONFIG_HOME}/terraform/terraformrc"
export CHECKPOINT_DISABLE TF_CLI_CONFIG_FILE

# }}}

# {{{ TFLint

TFLINT_PLUGIN_DIR="${XDG_CACHE_HOME}/tflint/plugins"
export TFLINT_PLUGIN_DIR

# }}}

# {{{ Vault

VAULT_CONFIG="${XDG_CONFIG_HOME}/vault/config"
export VAULT_CONFIG

# }}}

# {{{ Wget

WGETRC="${XDG_CONFIG_HOME}/wget/wgetrc"
export WGETRC

# }}}

# {{{ Local path

_path_prepend "${HOME}/.local/bin"
export PATH
unset -f _path_prepend

# }}}

# vim:filetype=sh:tabstop=2:shiftwidth=2:fdm=marker:
