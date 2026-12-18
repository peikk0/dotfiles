-- https://github.com/nvim-treesitter/nvim-treesitter
return {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = function()
        local default_parsers = {
            -- Bundled parsers
            'c',
            'lua',
            'markdown',
            'markdown_inline',
            'query',
            'vim',
            'vimdoc',
            -- Extra parsers
            'bash',
            'comment',
            'cpp',
            'diff',
            'dockerfile',
            'editorconfig',
            'embedded_template', -- ERB
            'fish',
            'git_config',
            'git_rebase',
            'gitattributes',
            'gitcommit',
            'gitignore',
            'go',
            'gomod',
            'gosum',
            'gotmpl',
            'gowork',
            'hcl',
            'helm',
            'html',
            'ini',
            'javascript',
            'jq',
            'json',
            'jsonnet',
            'luadoc',
            'make',
            'python',
            'regex',
            'requirements',
            'ruby',
            'rust',
            'sql',
            'ssh_config',
            'terraform',
            'toml',
            'xml',
            'yaml',
            'zsh',
        }
        require('nvim-treesitter').install(default_parsers):wait(300000)
    end,
    init = function()
        vim.treesitter.language.register('bash', 'sh')

        vim.api.nvim_create_autocmd('FileType', {
            group = vim.api.nvim_create_augroup('tree-sitter-enable', { clear = true }),
            callback = function(args)
                local lang = vim.treesitter.language.get_lang(args.match)
                if not lang or not vim.treesitter.language.add(lang) then
                    return
                end

                -- enable highlights if available
                if vim.treesitter.query.get(lang, 'highlights') then
                    vim.treesitter.start(args.buf)
                end

                -- enable indents if available
                if vim.treesitter.query.get(lang, 'indents') then
                    vim.bo[args.buf].indentexpr = require('nvim-treesitter').indentexpr
                end

                -- enable folds if available, until (and unless) an LSP provides better ones
                if vim.treesitter.query.get(lang, 'folds') and vim.api.nvim_get_current_buf() == args.buf then
                    require('util.folds').use_treesitter(vim.api.nvim_get_current_win())
                end
            end,
        })
    end,
}
