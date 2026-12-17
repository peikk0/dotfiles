-- https://github.com/SmiteshP/nvim-navic
-- Breadcrumbs (module > type > function) for the winbar, from the language server
return {
    'SmiteshP/nvim-navic',
    -- not lazy on LspAttach: its attach autocmd must exist before the first server attaches
    lazy = false,
    ---@module 'nvim-navic'
    ---@type Options|{}
    opts = {
        lsp = {
            auto_attach = true,
            preference = { 'marksman', 'helm_ls' }, -- where two servers offer symbols
        },
    },
    config = function(_, opts)
        require('nvim-navic').setup(opts)

        -- navic asks for symbols on attach, then only after an edit, and drops them when the server
        -- answers with nothing (still loading, reloading, ...). So ask again while there are none.
        local asked = {} ---@type table<integer, integer> time of the last request by buffer

        ---@param buf integer
        local function fill(buf)
            local client = vim.lsp.get_client_by_id(vim.b[buf].navic_client_id or -1)
            local lib = require('nvim-navic.lib')
            local tree = lib.get_tree(buf)
            if not client or (tree and tree.children) or vim.uv.now() - (asked[buf] or -2000) < 2000 then
                return
            end
            asked[buf] = vim.uv.now()
            local params = { textDocument = vim.lsp.util.make_text_document_params(buf) }
            client:request('textDocument/documentSymbol', params, function(err, symbols)
                if err or not symbols or not vim.api.nvim_buf_is_valid(buf) then
                    return
                end
                lib.update_data(buf, symbols)
                if buf == vim.api.nvim_get_current_buf() then
                    lib.update_context(buf)
                end
            end, buf)
        end

        local group = vim.api.nvim_create_augroup('navic_refresh', { clear = true })
        vim.api.nvim_create_autocmd({ 'BufEnter', 'CursorHold' }, {
            group = group,
            desc = 'Fetch missing breadcrumbs',
            callback = function(ev)
                fill(ev.buf)
            end,
        })
        vim.api.nvim_create_autocmd('LspProgress', {
            group = group,
            pattern = 'end',
            desc = 'Fetch missing breadcrumbs once the server has loaded',
            callback = function(ev)
                local client = vim.lsp.get_client_by_id(ev.data.client_id)
                for buf in pairs(client and client.attached_buffers or {}) do
                    fill(buf)
                end
            end,
        })
    end,
}
