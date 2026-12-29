# Dotfiles

My `~/.config/` directory, for Arch Linux and macOS, managed with [yadm](https://yadm.io/).

## Features

- **Theme:** [Catppuccin](https://catppuccin.com/) Mocha (dark) and Latte (light)
- **Fonts:** [Monaspace](https://monaspace.githubnext.com/) ([Nerd Font](https://github.com/ryanoasis/nerd-fonts) variant: Monaspice) and [Noto](https://fonts.google.com/noto)
- **GTK theme:** [Catppuccin GTK](https://github.com/Fausto-Korpsvart/Catppuccin-GTK-Theme)
- **Icon theme:** [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme)
- **Cursor theme:** [Catppuccin Mocha Dark](https://github.com/catppuccin/cursors)
- **Terminal:** [WezTerm](https://wezterm.org/) + [tmux](https://github.com/tmux/tmux)
- **Shell:** [fish](https://fishshell.com/) + [Starship](https://starship.rs/)
- **Editor:** [Neovim](https://neovim.io/)
- **XDG:** Mostly [XDG Base Directory](https://specifications.freedesktop.org/basedir-spec/latest/) compliant

## Installation

```sh
yadm clone https://gitlab.com/peikk0/dotfiles.git -w ~/.config --bootstrap
```

## Development

Commits are checked by [pre-commit](https://pre-commit.com/), which `mise` installs. In a clone, set it up with:

```sh
pre-commit install --install-hooks
```

To check the commits made with `yadm` too:

```sh
yadm enter pre-commit install --install-hooks
```

It stashes unstaged changes while it runs.
