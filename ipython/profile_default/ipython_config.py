"""
Configuration file for ipython.
"""

from IPython.terminal.prompts import Prompts, Token
from IPython.utils.PyColorize import Theme, theme_table
import os
import re
import select
import termios
import tty


def terminal_is_light():
    """Ask the terminal for its background colour (OSC 11), False if unknown."""
    try:
        fd = os.open("/dev/tty", os.O_RDWR | os.O_NOCTTY)
    except OSError:
        return False
    reply = b""
    try:
        attributes = termios.tcgetattr(fd)
        try:
            tty.setcbreak(fd, termios.TCSANOW)
            # Every terminal answers the second query (DA1), so there is no need
            # to wait for a timeout when the first one is not supported
            os.write(fd, b"\033]11;?\033\\\033[c")
            while not re.search(rb"\033\[\?[\d;]*c", reply):
                if not select.select([fd], [], [], 1)[0]:
                    break
                reply += os.read(fd, 100)
        finally:
            termios.tcsetattr(fd, termios.TCSANOW, attributes)
    except (OSError, termios.error):
        return False
    finally:
        os.close(fd)

    rgb = re.search(rb"\]11;rgb:([\da-f]+)/([\da-f]+)/([\da-f]+)", reply, re.I)
    if not rgb:
        return False
    red, green, blue = (int(c, 16) / (16 ** len(c) - 1) for c in rgb.groups())
    return 0.2126 * red + 0.7152 * green + 0.0722 * blue > 0.5


class MyPrompts(Prompts):
    def in_prompt_tokens(self):
        return [
            (Token, "\ue73c "),
            (Token.Prompt, "❯ "),
        ]

    def continuation_prompt_tokens(self, width=None):
        if width is None:
            width = self._width()
        return [
            (Token.Prompt, (' ' * (width - 5)) + "  \ue621 "),
        ]

    def out_prompt_tokens(self):
        return [
            (Token, "  "),
            (Token.Prompt, "❮ "),
        ]

c = get_config()

c.TerminalInteractiveShell.highlighting_style_overrides = {
    Token.Prompt: 'ansigreen',
    Token.OutPrompt: 'ansired',
    Token: 'ansiblue',
}

c.TerminalInteractiveShell.prompts_class = MyPrompts

c.TerminalIPythonApp.display_banner = False

# Catppuccin theme, Latte on a light terminal, Mocha otherwise
# https://github.com/catppuccin/python/issues/111#issuecomment-3114285378

catppuccin_theme = "catppuccin-latte" if terminal_is_light() else "catppuccin-mocha"
linux_theme = theme_table["linux"]
# theme_table is read-only and has no public way to register a theme
theme_table._by_name[catppuccin_theme] = Theme(
    catppuccin_theme,
    catppuccin_theme,
    linux_theme.extra_style,
    symbols=linux_theme.symbols,
)

c.TerminalInteractiveShell.true_color = True
c.TerminalInteractiveShell.colors = catppuccin_theme
