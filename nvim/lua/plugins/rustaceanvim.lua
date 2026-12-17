-- https://github.com/mrcjkb/rustaceanvim
return {
    'mrcjkb/rustaceanvim',
    version = '^9',
    lazy = false,
    init = function()
        ---@module 'rustaceanvim'
        ---@type rustaceanvim.Opts
        vim.g.rustaceanvim = {
            tools = {
                -- run :RustLsp testables through neotest (auto-detection misses it, as neotest is lazy-loaded)
                test_executor = 'neotest',
                crate_test_executor = 'neotest',
            },
            server = {
                default_settings = {
                    ['rust-analyzer'] = {
                        cargo = {
                            -- analyse every feature, so code behind optional features isn't greyed out
                            features = 'all',
                            -- separate target dir (target/rust-analyzer): no lock contention with cargo
                            targetDir = true,
                        },
                        files = {
                            exclude = {
                                '.direnv',
                                '.git',
                                '.jj',
                                '.github',
                                '.gitlab',
                                'bin',
                                'node_modules',
                                'target',
                                'venv',
                                '.venv',
                            },
                        },
                        check = {
                            command = 'clippy',
                        },
                        inlayHints = {
                            closingBraceHints = {
                                enable = false,
                            },
                        },
                    },
                },
            },
        }
    end,
}
