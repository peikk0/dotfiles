-- Which directories hold projects and which files are not worth listing, for the pickers and dashboard
local M = {}

-- Project directories (dashboard project list and <Leader>fp picker)
M.project_roots = { '~/projects', '~/src' }

---@param dir string
function M.in_project_roots(dir)
    for _, root in ipairs(M.project_roots) do
        root = vim.fs.normalize(root)
        if dir == root or vim.startswith(dir, root .. '/') then
            return true
        end
    end
    return false
end

-- Read once: vim.env is not allowed in the picker's fast-event context
local tmp_dir = vim.fs.normalize(vim.env.TMPDIR or '/tmp') .. '/'

-- Git's editor scratch files (COMMIT_EDITMSG, MERGE_MSG, rebase todo, ...) and temp files
-- '.git/' also matches bare repos (any directory named <name>.git)
---@param file string
function M.is_temporary(file)
    return file:find('.git/', 1, true) ~= nil or vim.startswith(file, '/tmp/') or vim.startswith(file, tmp_dir)
end

return M
