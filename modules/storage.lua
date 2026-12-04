local Storage = {
    core = nil
}

function Storage:init(core)
    self.core = core
end

local function serialize(val, indent)
    indent = indent or ""
    local t = type(val)

    if t == "number" or t == "boolean" then
        return tostring(val)
    elseif t == "string" then
        return string.format("%q", val)
    elseif t == "table" then
        local lines = { "{\n" }
        local nextIndent = indent .. "    "
        for k, v in pairs(val) do
            local keyStr = type(k) == "string" and string.format("[%q]", k) or ("[" .. tostring(k) .. "]")
            table.insert(lines, nextIndent .. keyStr .. " = " .. serialize(v, nextIndent) .. ",\n")
        end
        table.insert(lines, indent .. "}")
        return table.concat(lines)
    end
    return "nil"
end

function Storage:save(filename, data)
    assert(type(data) == "table", "Storage:save принимает только таблицы!")
    local content = "return " .. serialize(data)
    local ok, err = love.filesystem.write(filename, content)
    if not ok then
        print("[Storage] Ошибка сохранения: " .. tostring(err))
    end
    return ok
end

function Storage:load(filename, defaultData)
    if not love.filesystem.getInfo(filename) then
        return defaultData or {}
    end

    local chunk, err = love.filesystem.load(filename)
    if not chunk then
        print("[Storage] Ошибка чтения файла: " .. tostring(err))
        return defaultData or {}
    end

    setfenv(chunk, {})
    local ok, result = pcall(chunk)
    if ok and type(result) == "table" then
        return result
    end
    return defaultData or {}
end

return Storage
