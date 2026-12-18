-- Filetype picker, for <Leader>ft and the winbar
local M = {}

--- Set the filetype of the current buffer from a picker
function M.pick()
    Snacks.picker.select(vim.fn.getcompletion('', 'filetype'), {
        prompt = 'Filetype',
        format_item = function(ft, chunks)
            if not chunks then
                return ft -- the text that is searched
            end
            local icon, hl = Snacks.util.icon(ft, 'filetype', { fallback = { file = '󰈔' } })
            return { { icon .. ' ', hl or 'SnacksPickerIcon' }, { ft } }
        end,
    }, function(ft)
        if ft then
            vim.bo.filetype = ft
        end
    end)
end

return M
