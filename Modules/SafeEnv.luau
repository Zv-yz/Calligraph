local SafeEnv = {}

function SafeEnv.BuildSafeEnv(Env : { [string]: any }?)
    local visited = {}

    local function process(v)
        local tv = type(v)
        if tv == "table" then
            if visited[v] then
                return visited[v]
            end
            local t = {}
            visited[v] = t
            for k, val in pairs(v) do
                -- Deep-copy both keys and values; if you only ever use string keys, you can keep k as-is.
                t[process(k)] = process(val)
            end
            local mt = getmetatable(v)
            if mt ~= nil then
                setmetatable(t, process(mt))
            end
            return t
        elseif typeof(v) == "function" then
            -- clonefunction may not exist in all environments; fall back to original.
            if typeof(clonefunction) == "function" then
                return clonefunction(v)
            end
            return v
        else
            return v
        end
    end

    local SEnv = {}
    if Env then
        for Key, Value in pairs(Env) do
            SEnv[process(Key)] = process(Value)
        end
    end
    return SEnv
end

return SafeEnv