# shellcheck shell=bash
setenv SHELL /usr/bin/fish

# the plugins installed by fisher
copy_live fish/fisher_records
if [[ -e $HOME/.config/fish/fisher_records ]]; then
  # fisher records each file of a plugin as file=~/.config/fish/...
  while read -r f; do
    f=${f#file=}
    f=${f/#\~/$HOME}
    if [[ $f == "$HOME/.config/"* ]]; then
      copy_live "${f#"$HOME/.config/"}"
    else
      echo "${0##*/}: not copied, outside $HOME/.config: $f" >&2
    fi
  done < <(grep -o 'file=[^[:space:]]*' "$HOME/.config/fish/fisher_records")
fi
