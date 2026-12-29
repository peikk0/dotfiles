-- Every keymap has a desc. Reads the files without running them.
-- Run with `nvim --clean -l`.

local root = vim.fs.dirname(vim.fs.dirname(vim.fs.abspath(arg[0])))

local queries = {
    -- vim.keymap.set() calls, and calls of the local `map` wrappers around it
    call = [[(function_call name: (_) @name arguments: (arguments) @args (#any-of? @name "vim.keymap.set" "map"))]],
    -- the `keys` of the plugin specs
    keys = [[(field name: (identifier) @name value: (table_constructor) @keys (#eq? @name "keys"))]],
}
for kind, query in pairs(queries) do
    queries[kind] = vim.treesitter.query.parse('lua', query)
end

local missing = {}

local files = vim.fs.find(function(name)
    return name:match('%.lua$') ~= nil
end, { path = root .. '/nvim/lua', type = 'file', limit = math.huge })

for _, file in ipairs(files) do
    local source = table.concat(vim.fn.readfile(file), '\n')
    local tree = vim.treesitter.get_string_parser(source, 'lua'):parse()[1]
    local function text(node)
        return vim.treesitter.get_node_text(node, source)
    end
    local function report(node)
        table.insert(missing, ('%s:%d'):format(file:sub(#root + 2), node:start() + 1))
    end
    local function matches(query)
        local iter = query:iter_matches(tree:root(), source)
        return function()
            local _, match = iter()
            if not match then
                return nil
            end
            local captures = {}
            for id, nodes in pairs(match) do
                captures[query.captures[id]] = nodes[1]
            end
            return captures
        end
    end

    for c in matches(queries.call) do
        local last = c.args:named_child(3)
        if not last or (text(c.name) == 'vim.keymap.set' and not text(last):match('desc')) then
            report(c.args)
        end
    end

    for c in matches(queries.keys) do
        -- the entries of lazy.nvim are unnamed tables of a lhs and maybe a rhs
        for entry in c.keys:iter_children() do
            local value = entry:named() and entry:type() == 'field' and #entry:field('name') == 0
            value = value and entry:field('value')[1]
            if value and value:type() == 'table_constructor' then
                local positional, desc = 0, false
                for field in value:iter_children() do
                    if field:type() == 'field' then
                        local name = field:field('name')[1]
                        if not name then
                            positional = positional + 1
                        elseif text(name) == 'desc' then
                            desc = true
                        end
                    end
                end
                if positional > 1 and not desc then
                    report(value)
                end
            end
        end
    end
end

if #missing > 0 then
    io.stderr:write('keymaps without a desc:\n  ' .. table.concat(missing, '\n  ') .. '\n')
    os.exit(1)
end
