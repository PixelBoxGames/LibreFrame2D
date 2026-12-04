local i18n = {
    current = "en",
    fallback = "en",
    dictionaries = {},
    core = nil
}

function i18n:detectSystemLocale()
    local env = os.getenv("LC_ALL") or os.getenv("LANG") or "en"
    local code = env:match("^([a-zA-Z]+)")
    return code and code:lower() or "en"
end

function i18n:loadLocale(lang)
    local path = "locales." .. lang
    local ok, dict = pcall(require, path)
    if ok and type(dict) == "table" then
        self.dictionaries[lang] = dict
        return true
    end
    return false
end

function i18n:setLocale(lang)
    if not self.dictionaries[lang] then
        if not self:loadLocale(lang) then
            print("[i18n] : Table not found " .. tostring(lang))
            return false
        end
    end

    self.current = lang
    if self.core then
        self.core.events:emit("locale_changed", lang)
    end
    return true
end

local function resolve(dict, key)
        if not dict then return nil end
        local node = dict
        for part in key:gmatch("[^%.]+") do
            if type(node) ~= "table" then return nil end
            node = node[part]
        end
        return node
end

function i18n:t(key, vars)
    local str = resolve(self.dictionaries[self.current], key) or resolve(self.dictionaries[self.fallback], key) or key

    if type(str) == "string" and vars then
        str = str:gsub("{(.-)}", function(varName)
            return tostring(vars[varName] or ("{" .. varName .. "}"))
        end)
    end

    return str
end

function i18n:init(core)
    self.core = core
    self:loadLocale(self.fallback)

    local sysLang = self:detectSystemLocale()
    if not self:setLocale(sysLang) then
        self:setLocale(self.fallback)
    end
end

return i18n
