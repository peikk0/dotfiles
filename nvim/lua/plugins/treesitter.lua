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
            'kdl',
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

        -- restricts the injections of after/queries/toml to mise config files
        vim.treesitter.query.add_predicate('is-mise?', function(_, _, source)
            -- the source is a string, not a buffer, when parsing a string
            return type(source) == 'number' and require('util.mise').is_config(source)
        end, { force = true })

        vim.api.nvim_create_autocmd('FileType', {
            group = vim.api.nvim_create_augroup('tree-sitter-enable', { clear = true }),
            callback = function(args)
                -- folds are set on the current window, so only for the buffer it shows
                require('util.treesitter').enable(args.buf, args.match, vim.api.nvim_get_current_win())
            end,
        })
    end,
}
