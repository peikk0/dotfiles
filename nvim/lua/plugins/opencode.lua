-- https://github.com/sudo-tee/opencode.nvim
return {
    'sudo-tee/opencode.nvim',
    dependencies = {
        'folke/snacks.nvim',
        'saghen/blink.cmp',
    },
    cmd = 'Opencode',
    keys = {
        -- entry points only: setup() then defines the full <Leader>o… keymap set
        { '<Leader>og', desc = 'Toggle Opencode window' },
        { '<Leader>oi', desc = 'Open Opencode input' },
        { '<Leader>oI', desc = 'Open Opencode input (new session)' },
        { '<Leader>oy', mode = 'v', desc = 'Add selection to Opencode context' },
    },
    ---@module 'opencode'
    ---@type OpencodeConfig|{}
    opts = {
        preferred_picker = 'snacks',
        default_mode = 'build',
        keymap = {
            editor = {
                -- <Leader>ot also starts the output toggles, so it would wait for the timeout
                ['<leader>ot'] = false,
                ['<leader>of'] = { 'toggle_focus', desc = 'Toggle focus' },
            },
        },
    },
}
