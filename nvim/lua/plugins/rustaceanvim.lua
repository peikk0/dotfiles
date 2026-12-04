-- https://github.com/mrcjkb/rustaceanvim
return {
    'mrcjkb/rustaceanvim',
    version = '^9',
    lazy = false,
    init = function()
        ---@module 'rustaceanvim'
        ---@type rustaceanvim.Opts
        vim.g.rustaceanvim = {
            server = {
                default_settings = {
                    ['rust-analyzer'] = {
                        cargo = {
                            -- separate target dir (target/rust-analyzer): no lock contention with cargo
                            targetDir = true,
                        },
                        check = {
                            command = 'clippy',
                        },
                        procMacro = {
                            enable = true,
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
