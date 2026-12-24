-- Treesitter in a buffer: enabling it, whether it is in use, and changes to the installed parsers.
-- Used by plugins/treesitter.lua, util.lualine.winbar and util.lualine.updates
local M = {}

--- Turn on what the parser of the filetype supports, if it is installed
---@param buf integer
---@param filetype string
---@param win integer window to fold, if it still shows the buffer
function M.enable(buf, filetype, win)
    local lang = vim.treesitter.language.get_lang(filetype)
    if not lang or not vim.treesitter.language.add(lang) then
        return
    end

    -- enable highlights if available
    if vim.treesitter.query.get(lang, 'highlights') then
        vim.treesitter.start(buf)
    end

    -- enable indents if available
    if vim.treesitter.query.get(lang, 'indents') then
        vim.bo[buf].indentexpr = require('nvim-treesitter').indentexpr
    end

    -- enable folds if available, until (and unless) an LSP provides better ones
    if vim.treesitter.query.get(lang, 'folds') and vim.api.nvim_win_is_valid(win) then
        if vim.api.nvim_win_get_buf(win) == buf then
            require('util.folds').use_treesitter(win)
        end
    end
end

local listeners = {} ---@type fun()[]
local watcher ---@type uv.uv_fs_event_t?

local function notify()
    for _, listener in ipairs(listeners) do
        listener()
    end
end

--- Call back after any :TS command or plugin update. The User TSUpdate event fires when they
--- start, and they write a parser's revision file when it is installed.
---@param callback fun()
function M.on_parsers_change(callback)
    listeners[#listeners + 1] = callback
    if watcher then
        return
    end
    vim.api.nvim_create_autocmd('User', {
        group = vim.api.nvim_create_augroup('treesitter_parsers', { clear = true }),
        pattern = 'TSUpdate',
        callback = notify,
    })
    watcher = assert(vim.uv.new_fs_event())
    watcher:start(require('nvim-treesitter.config').get_install_dir('parser-info'), {}, vim.schedule_wrap(notify))
end

local installed = {} ---@type table<string, boolean> by language, as looking for a parser is not free
local watching = false

local function forget_installed()
    installed = {}
end

---@param lang string
---@return boolean
local function is_installed(lang)
    if not watching then
        watching = true
        M.on_parsers_change(forget_installed)
    end
    if installed[lang] == nil then
        -- not language.add(), which would also load the parser
        installed[lang] = #vim.api.nvim_get_runtime_file('parser/' .. lang .. '.*', false) > 0
    end
    return installed[lang]
end

---@alias util.treesitter.Status
---| 'active' # highlighting the buffer
---| 'off' # installed, but not highlighting
---| 'missing' # available, but not installed

---@param buf integer
---@return util.treesitter.Status? status nil when there is no parser for the filetype
---@return string? lang
function M.status(buf)
    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if not lang then
        return nil
    end
    if vim.treesitter.highlighter.active[buf] then
        return 'active', lang
    end
    if is_installed(lang) then
        return 'off', lang
    end
    if require('nvim-treesitter.parsers')[lang] then
        return 'missing', lang
    end
    return nil
end

--- Install a parser, then use it in the buffer
---@param buf integer
---@param lang string
---@param win integer window showing the buffer
function M.install(buf, lang, win)
    require('nvim-treesitter').install(lang):await(vim.schedule_wrap(function(err)
        forget_installed()
        -- nvim-treesitter reports its own errors, so there is nothing to add
        if not err and vim.api.nvim_buf_is_valid(buf) then
            M.enable(buf, vim.bo[buf].filetype, win)
        end
    end))
end

return M
