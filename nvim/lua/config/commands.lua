-- User commands

-- Toggle a snacks terminal (login shell, see terminal.shell in plugins/snacks.lua)
-- :Terminal [bottom|top|left|right|float], :2Terminal for a second terminal
local terminal_positions = { 'bottom', 'top', 'left', 'right', 'float' }
vim.api.nvim_create_user_command('Terminal', function(opts)
    local position = opts.args ~= '' and opts.args or 'bottom'
    if not vim.tbl_contains(terminal_positions, position) then
        vim.notify('Terminal: invalid position ' .. position, vim.log.levels.ERROR)
        return
    end
    Snacks.terminal.toggle(nil, {
        count = opts.count > 0 and opts.count or 1,
        win = { position = position },
    })
end, {
    nargs = '?',
    count = 0,
    complete = function()
        return terminal_positions
    end,
    desc = 'Toggle a terminal with the login shell',
})
