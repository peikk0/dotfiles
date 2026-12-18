-- https://github.com/Saecki/crates.nvim
return {
    'saecki/crates.nvim',
    event = { 'BufRead Cargo.toml' },
    ---@module 'crates'
    ---@type crates.UserConfig
    opts = {
        lsp = {
            enabled = true,
            actions = true,
            completion = true,
            hover = true,
        },
        on_attach = function(bufnr)
            local crates = require('crates')
            local function map(mode, lhs, rhs, desc)
                vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = 'Crates: ' .. desc })
            end

            map('n', '<Leader>ct', crates.toggle, 'toggle')
            map('n', '<Leader>cr', crates.reload, 'reload')

            map('n', '<Leader>cv', crates.show_versions_popup, 'versions popup')
            map('n', '<Leader>cf', crates.show_features_popup, 'features popup')
            map('n', '<Leader>cd', crates.show_dependencies_popup, 'dependencies popup')

            map('n', '<Leader>cu', crates.update_crate, 'update crate')
            map('v', '<Leader>cu', crates.update_crates, 'update crates')
            map('n', '<Leader>ca', crates.update_all_crates, 'update all')
            map('n', '<Leader>cU', crates.upgrade_crate, 'upgrade crate')
            map('v', '<Leader>cU', crates.upgrade_crates, 'upgrade crates')
            map('n', '<Leader>cA', crates.upgrade_all_crates, 'upgrade all')

            map('n', '<Leader>cx', crates.expand_plain_crate_to_inline_table, 'expand to inline table')
            map('n', '<Leader>cX', crates.extract_crate_into_table, 'extract into table')

            map('n', '<Leader>cH', crates.open_homepage, 'open homepage')
            map('n', '<Leader>cR', crates.open_repository, 'open repository')
            map('n', '<Leader>cD', crates.open_documentation, 'open documentation')
            map('n', '<Leader>cC', crates.open_crates_io, 'open crates.io')
            map('n', '<Leader>cL', crates.open_lib_rs, 'open lib.rs')
        end,
    },
}
