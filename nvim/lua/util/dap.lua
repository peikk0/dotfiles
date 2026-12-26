-- Which stack frames nvim-dap shows and jumps to, set up by plugins/dap.lua
local M = {}

---@param dap table the nvim-dap module
function M.setup(dap)
    -- Hide the standard libraries from the stack.
    -- dap-view hides subtle frames in its Threads tab; press `t` there to show them again.
    -- These are Lua patterns matched against each frame's file path
    local subtle_paths = {
        -- Rust: rustaceanvim maps the standard library to the rustup toolchain
        '/rustlib/src/rust/',

        -- Go: the standard library lives in a different place for each install method
        '/usr/lib/go/src/', -- Linux system package
        '/Cellar/go@?[%d%.]*/[^/]+/libexec/src/', -- Homebrew
        '/opt/go@?[%d%.]*/libexec/src/', -- Homebrew, through the opt symlink
        '/%.?goenv/versions/[^/]+/src/', -- goenv
        '/mise/installs/go/[^/]+/src/', -- mise
        '/golang%.org/toolchain@', -- downloaded by GOTOOLCHAIN=auto
    }
    dap.listeners.before.stackTrace['mark-subtle-frames'] = function(_, err, response)
        if err or not response then
            return
        end
        for _, frame in ipairs(response.stackFrames or {}) do
            local path = frame.source and frame.source.path
            for _, subtle_path in ipairs(subtle_paths) do
                if path and path:find(subtle_path) then
                    frame.presentationHint = 'subtle'
                end
            end
        end
    end

    -- A panic stops deep inside std, so nvim-dap lands on a frame that isn't ours.
    -- Move to the first frame we can edit instead
    ---@type table<dap.Session, true>
    local stepping = setmetatable({}, { __mode = 'k' })
    dap.listeners.before.event_stopped['jump-to-user-frame'] = function(session, body)
        -- Stepping in is deliberate, so leave it alone
        stepping[session] = body.reason == 'step' or nil
    end
    ---@param frame dap.StackFrame?
    ---@return boolean
    local function is_user_frame(frame)
        -- A frame without a path is disassembly (`sourceReference` only)
        return frame ~= nil and frame.presentationHint ~= 'subtle' and (frame.source and frame.source.path) ~= nil
    end
    dap.listeners.after.stackTrace['jump-to-user-frame'] = function(session, err, response)
        local current = session.current_frame
        if err or not response or stepping[session] or is_user_frame(current) then
            return
        end
        -- nvim-dap sets `current_frame` from this response before after-listeners run,
        -- so anything else is a stack trace it did not jump with
        if not current or not vim.tbl_contains(response.stackFrames or {}, current) then
            return
        end
        for _, frame in ipairs(response.stackFrames) do
            if is_user_frame(frame) then
                session:_frame_set(frame)
                return
            end
        end
    end
end

return M
