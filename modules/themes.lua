local themes = {
    current = "light",
    fallback = "light",
    loaded = {},
    core = nil
}

local function resolve(dict, key)
    if not dict or not key then return nil end
    local node = dict
    for part in key:gmatch("[^%.]+") do
        if type(node) ~= "table" then return nil end
        node = node[part]
    end
    return node
end

function themes:load(name)
    local path = "themes." .. name
    local ok, data = pcall(require, path)
    if ok and type(data) == "table" then
        self.loaded[name] = data
        return true
    end
    return false
end

function themes:set(name)
    if not self.loaded[name] and not self:load(name) then
        return false
    end
    self.current = name
    if self.core and self.core.events then
        self.core.events:emit("theme_changed", name)
    end
    return true
end

-- Получить значение по ключу ("btn.primary.normal") или всю текущую тему, если ключ не передан
function themes:get(key, default)
    local active = self.loaded[self.current]
    if not active then
        self:load(self.current)
        active = self.loaded[self.current]
    end

    if not key then
        return active or self.loaded[self.fallback]
    end

    local val = resolve(active, key)
    if val == nil then
        val = resolve(self.loaded[self.fallback], key)
    end
    return (val ~= nil) and val or default
end

function themes:init(core)
    self.core = core
    self:load(self.fallback)
    self:set(self.current)
end

function themes:setTheme(theme)
    self.current = theme

    return true
end

return themes
