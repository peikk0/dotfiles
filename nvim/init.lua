-- mise tools (LSP servers, linters, formatters), whatever started Neovim.
-- Before the plugins, which look for them when they load
vim.env.PATH = vim.fs.dirname(vim.fn.stdpath('data')) .. '/mise/shims:' .. vim.env.PATH

require('config.lazy')
require('config.options')
require('config.keymap')
require('config.autocommands')
require('config.commands')
