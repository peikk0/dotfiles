-- Options

-- General

vim.opt.shell = '/bin/sh' -- force use of a POSIX shell to avoid using the login shell (fish)
vim.opt.updatetime = 250
vim.opt.title = true

-- Sessions (persistence.nvim)

-- Skip terminals and empty windows
vim.opt.sessionoptions = {
    'buffers',
    'curdir',
    'tabpages',
    'winsize',
    'help',
    'globals',
    'skiprtp',
    'folds',
}

-- Appearance

vim.opt.termguicolors = true
vim.opt.guicursor = '' -- disable cursor shape changes
vim.opt.cursorline = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.pumborder = 'rounded'
vim.opt.winborder = 'rounded'

-- Text display

vim.opt.conceallevel = 2
vim.opt.display = { 'lastline', 'uhex' }
vim.opt.showbreak = ' '
vim.opt.list = true
vim.opt.listchars = {
    tab = '⇥‐',
    trail = '•',
    extends = '⇉',
    precedes = '⇇',
    nbsp = '␣',
}
vim.opt.fillchars = {
    vert = '▚',
    fold = ' ',
}

-- Folding

vim.o.foldtext = function()
    return require('util.folds').foldtext()
end

-- Scrolling

vim.opt.scrolloff = 3
vim.opt.sidescrolloff = 5

-- Editing

vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.smartindent = true
vim.opt.virtualedit = 'block'

-- Search

vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Diff

vim.opt.diffopt:append('vertical')

-- Filetypes

-- OpenTofu files are not detected by default
vim.filetype.add({ extension = { tofu = 'terraform' } })

-- Diagnostics

-- Errors first, floats showing the source (rustc, clippy, ...)
vim.diagnostic.config({
    severity_sort = true,
    float = {
        source = true,
    },
})
