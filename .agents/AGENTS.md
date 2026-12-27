# Dotfiles: Agent Guidelines

This is `~/.config/`, managed with [yadm](https://yadm.io/). Use `yadm` instead of `git`.

## Overview

- The shell is fish.
- Neovim is the primary, full-featured editor. Vim is the backup, with just enough configuration to look and feel good.
- The terminal is WezTerm.
- tmux is the multiplexer. WezTerm is configured to look and feel like it.

## Workflow

- Never commit, push or `yadm add`. I do those myself.
- Never run commands on the whole of `~/.config/`: most of it is untracked. Name tracked files or directories, or use `yadm list -a`.

## Configuration

- Configurations must work on both Arch Linux and macOS, where applicable.
- I run the latest version of every tool: no support or fallbacks for older ones.
- Follow the XDG Base Directory specification wherever the application allows. Otherwise, keep the file here and link it in `mise/conf.d/dotfiles.toml`. Links there need `mode = "symlink"`.
- Edit yadm templates and alternates (files with a `##` suffix), never the files generated from them. Then run `yadm alt`.
- Configs can reload live: every edit must leave them working, even for a moment.
- Write real glyphs, not `\u` escapes, and check that they survived the edit.

## Environment variables

- Variables that apply all the time go in `sh/inc/00-env.sh`, and also in `fish/config.fish`. Keep them in sync.
- Variables useful only in interactive shells go in `fish/config.fish` alone.
- Linux graphical session variables go in `uwsm/env`. It already sources `sh/profile`, so do not repeat common variables there.

## Neovim

- Never run `nvim` unless asked, except with a separate test config.
- Keep `nvim/lua/plugins/` light; logic goes in `nvim/lua/util/`.
- Every keymap has a `desc`. Check for conflicts and consistency with existing keymaps, and update `plugins/which-key.lua` for new groups.

## Theme

- Use Catppuccin Mocha for dark mode (the default) and Catppuccin Latte for light mode.
- Applications should switch between dark and light automatically, when possible.
- Neovim is the reference for how other UIs should look.
- Keep colours consistent across applications. Neovim, Vim, Yazi, tmux and WezTerm should match closely, with only accent colours differing.
- The git status in the Starship prompt must match the one in the Neovim status lines.
- Fonts are Monaspice (Monaspace Nerd Font) and Noto.
- Use emojis and Nerd Font symbols in UIs.

## Packages

- `yadm/bootstrap` sets up a new machine.
- `mise` installs both system packages (pacman, Homebrew) and its own tools.
- System packages go in `mise/conf.d/packages.toml` (both `pacman:` and `brew:`, each with `os`), tools in `mise/conf.d/tools.toml`.
- Install development tools (language servers, linters, formatters, debuggers) as `mise` tools, to keep them current and switch versions per project. Everything else is usually a system package.

## Platform-specific directories

- **Linux only:** `darkman/`, `dunst/`, `fuzzel/`, `gtk-3.0/`, `gtk-4.0/`, `sway/`, `swayidle/`, `swaylock/`, `systemd/`, `uwsm/`, `waybar/`, `xdg-desktop-portal/`
- **macOS only:** `homebrew/`

## Checks

Run from `~/.config/` on the changed files, before finishing. CI is `.gitlab/ci.yml`.

| Files | Commands |
|---|---|
| Shell | `shellcheck --external-sources --source-path=SCRIPTDIR FILE`, `shfmt -d -i 2 -ci FILE` |
| fish | `fish_indent --check FILE`, `fish --no-execute FILE` (one file at a time) |
| Lua | `stylua --check FILE` (from `nvim/`, `wezterm/` or `yazi/`, to pick up their config), `lua-ls` below |
| TOML (not `##template`) | `tombi lint FILE`, `tombi format --check FILE` |
| YAML | `yamllint --strict FILE` |
| JSON, JSONC | `prettier --check FILE` |
| Vim | `vint --color --warning FILE` |

`lua-ls` only checks directories: given a single file, it passes without checking. Add no new warnings or errors compared with before your change.

```sh
mkdir -p /tmp/opencode/luals
echo '{"runtime.version":"LuaJIT","workspace.library":["/usr/share/nvim/runtime"]}' >/tmp/opencode/luals/config.json
lua-language-server --check="$HOME/.config/nvim" --configpath=/tmp/opencode/luals/config.json --checklevel=Warning --logpath=/tmp/opencode/luals
```

Do not run `lua-ls` on `yazi/`. The runtime path is for Linux.

For WezTerm, load the `wezterm-types` library, or warnings are missed:

```sh
mkdir -p /tmp/opencode/luals
printf '{"runtime.version":"Lua 5.4","workspace.library":["%s"]}' "$HOME/.local/share/nvim/lazy/wezterm-types/lua" >/tmp/opencode/luals/wezterm.json
lua-language-server --check="$HOME/.config/wezterm" --configpath=/tmp/opencode/luals/wezterm.json --checklevel=Warning --logpath=/tmp/opencode/luals
```

Also check that the changed config loads:

- WezTerm: run `wezterm --config-file wezterm.lua ls-fonts --text a >/dev/null` from `wezterm/`. Any stderr output is a problem.
- tmux: `tmux -L check -f /dev/null new-session -d`, then `tmux -L check source-file tmux/tmux.conf` (any output is a problem), then `tmux -L check kill-server`.
