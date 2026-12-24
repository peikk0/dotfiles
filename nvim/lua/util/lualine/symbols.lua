-- Icons of the statusline, winbar and tabline
local M = {}

-- used by all three bars; lualine puts the count right after, hence the space
M.diagnostics = { error = ' ', warn = ' ', info = ' ', hint = ' ' }

-- winbar
M.treesitter = '' -- also the parser update count
M.modified = '●'
M.line = ''
M.column = ''
M.diff = { added = ' ', modified = ' ', removed = ' ' }
M.fileformat = { unix = '', dos = '', mac = '' }

-- statusline
M.neovim = ''
M.repository = ''
M.directory = ''
M.branch = ''
M.git = { -- as in the starship prompt
    conflicted = '',
    stashed = '',
    deleted = '',
    renamed = '',
    modified = '',
    staged = '',
    untracked = '',
    ahead = '',
    behind = '',
}
M.debug = ''
M.tests = { label = '', passed = '', failed = '' }
M.lsp = ''
M.done = ''
M.spinner = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }
M.updates = { parsers = M.treesitter, lazy = '󰒲', mason = '' }

return M
