local M = {}

function M.is_tofu(bufnr)
    local path = vim.api.nvim_buf_get_name(bufnr)
    local dir = vim.fs.dirname(path)

    if vim.endswith(path, '.tofu') or #vim.fn.globpath(dir, '*.tofu', false, true) > 0 then
        return true
    end

    local lock = vim.fs.joinpath(dir, '.terraform.lock.hcl')
    if vim.fn.filereadable(lock) == 1 then
        for _, line in ipairs(vim.fn.readfile(lock)) do
            if line:match('^%s*provider%s+"registry%.opentofu%.org/') then
                return true
            end
        end
    end

    return false
end

function M.root_dir(opts)
    return function(bufnr, on_dir)
        if M.is_tofu(bufnr) == opts.tofu then
            on_dir(vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
        end
    end
end

function M.formatters(bufnr)
    return { M.is_tofu(bufnr) and 'tofu_fmt' or 'terraform_fmt' }
end

return M
