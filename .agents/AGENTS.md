# Dotfiles: Agent Guidelines

These are the dotfiles of `~/.config/`, managed with [yadm](https://yadm.io/). Work in the clone, `~/src/dotfiles`, with `git`.

## Overview

- The shell is fish.
- Neovim is the primary, full-featured editor. Vim is the backup, with just enough configuration to look and feel good.
- The terminal is WezTerm.
- tmux is the multiplexer. WezTerm is configured to look and feel like it.

## Workflow

- Never write to the live `~/.config/`, and never run `yadm` on it.
- Commit on `agent/<topic>` branches based on `main`, with a plain `git commit`. Never push.
- Only change `main` when the user asks you to merge a branch into it. Keep its history clean: squash related commits together, and leave unrelated ones separate.
- Commits on `main` are signed: `git rebase --force-rebase --gpg-sign main BRANCH`, `git switch main`, then `git merge --ff-only BRANCH`. If signing fails, stop and tell the user.
- Commit messages are Conventional Commits, and the scope is mandatory.
- Never pass `git -c`: it changes what you commit with.
- The user fetches from the clone to test live, and does all the pushing.
- Configs can reload live: every commit must leave them working.
- Run commands from the root of the clone, without `cd` or `git -C`, so that the permission rules in `.opencode/` match them. In a new clone, run `.agents/setup`.

## Checks

- pre-commit runs on each commit. To run it earlier, `git add` the changes, then `pre-commit run`. Formatters rewrite files: review and add them again. CI is `.gitlab/ci.yml`.
- pre-commit does not check that configs load. For changed ones, in the sandbox:
  - WezTerm: `.agents/sandbox wezterm --config-file wezterm/wezterm.lua ls-fonts --text a >/dev/null`. Any stderr output is a problem.
  - tmux: `.agents/sandbox sh -c 'tmux -f /dev/null new-session -d && tmux source-file tmux/tmux.conf'`. Any output is a problem.
  - fish: `.agents/sandbox fish -ic exit`. Any output is a problem: it exits 0 even on errors.
  - Neovim: `.agents/sandbox nvim --headless +qa`. Any output is a problem: it exits 0 even on errors.
  - Vim: `.agents/sandbox vim -N -es -u ~/.config/vim/vimrc -c 'qa!'`. It is silent: a non-zero exit code is a problem.
  - Sway: `.agents/sandbox --gpu sway --unsupported-gpu --validate`. A non-zero exit code is a problem.

## Testing

- Run changed configs with `.agents/sandbox COMMAND`, never directly: they would read and change the live files.
- The sandbox is Linux only. On macOS, do not run configs: leave live testing to the user.
- It runs against a throwaway copy of the clone, with the installed tools and plugins, and no network or secrets.
- Its setup may print `✓ Installed … glab` before the output of any command: ignore that line.
- What a tool needs from the sandbox (mounts, variables, files to copy) goes in `.agents/sandbox.d/TOOL.sh`.
- It generates the yadm alternates and templates, and applies the mise dotfiles links and hooks. Test another class with `--class laptop`.
- Do not download what is already installed. Use `--net` only to fetch a new or updated plugin: it is kept in `~/.cache/dotfiles-sandbox/`.
- TUIs: run them in a sandboxed `tmux -L NAME`, and read them with `capture-pane -p`, all within one sandbox command.
- Git status, in Starship or Neovim: the sandbox has no repository, so `git init` one under `/tmp` first.
- `ya`: it is real in the sandbox, and `ya pkg list` works offline. To test fetching, or the mise hooks, use `--net`, then run `ya pkg …` or `mise dot apply --yes`.
- Neovim: `--headless` never loads the `VeryLazy` plugins, LSP included. Test those in a sandboxed tmux.
- Graphical tools: `--gpu`, then run `sway` under `dbus-run-session`, export `WAYLAND_DISPLAY=wayland-1` and `SWAYSOCK` (`$XDG_RUNTIME_DIR/sway-ipc*`) before starting its clients, and take screenshots with `grim /tmp/out/NAME.png`, found in `~/.cache/dotfiles-sandbox/out/`. On NVIDIA, use `sway --unsupported-gpu`, and `wezterm --config 'front_end="Software"' start`.

## Configuration

- Configurations must work on both Arch Linux and macOS, where applicable.
- The user runs the latest version of every tool: no support or fallbacks for older ones.
- Follow the XDG Base Directory specification wherever the application allows. Otherwise, keep the file here and link it in `mise/conf.d/dotfiles.toml`, normally with `mode = "symlink"`.
- Edit yadm templates and alternates (files with a `##` suffix), never the files generated from them. The sandbox generates them.

## Environment variables

- Variables that apply all the time go in `sh/inc/00-env.sh`, and also in `fish/config.fish`. Keep them in sync.
- Variables useful only in interactive shells go in `fish/config.fish` alone.
- Linux graphical session variables go in `uwsm/env`. It already sources `sh/profile`, so do not repeat common variables there.

## Neovim

- Keep `nvim/lua/plugins/` light; logic goes in `nvim/lua/util/`.
- Check new keymaps for conflicts and consistency with existing ones, and update `plugins/which-key.lua` for new groups.

## Theme

These are guidelines, not hard rules.

- Use Catppuccin Mocha for dark mode (the default) and Catppuccin Latte for light mode.
- Applications should switch between dark and light automatically, when possible.
- Neovim is the reference for how other UIs should look.
- Keep colours consistent across applications. Neovim, Vim, Yazi, tmux and WezTerm should match closely, with only accent colours differing.
- The git status in the Starship prompt should match the one in the Neovim status lines.
- Fonts are Monaspice (Monaspace Nerd Font) and Noto.
- Use emojis and Nerd Font symbols in UIs.

## Packages

- `yadm/bootstrap` sets up a new machine.
- `mise` installs both system packages (pacman, Homebrew) and its own tools.
- System packages go in `mise/conf.d/packages.toml` (both `pacman:` and `brew:`). Group development tools by language, format or purpose in `mise/conf.d/`.
- Install development tools (language servers, linters, formatters, debuggers) as `mise` tools, to keep them current and switch versions per project. Everything else is usually a system package.

## Platform-specific directories

- **Linux only:** `darkman/`, `dunst/`, `fuzzel/`, `gtk-3.0/`, `gtk-4.0/`, `sway/`, `swayidle/`, `swaylock/`, `systemd/`, `uwsm/`, `waybar/`, `xdg-desktop-portal/`
- **macOS only:** `homebrew/`
