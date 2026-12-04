local Assets = {
    core = nil,
    cache = {
        images = {},
        fonts = {},
        audio = {}
    },
    defaultFontPath = "assets/fonts/default.ttf",
    iconFontPath = "assets/fonts/icons.ttf"
}

function Assets:init(core)
    self.core = core
end

function Assets:font(size, path)
    size = size or 14
    path = path or self.defaultFontPath
    local key = path .. ":" .. tostring(size)

    if not self.cache.fonts[key] then
        local font = love.graphics.newFont(path, size)
        if love.filesystem.getInfo(self.iconFontPath) then
            local iconFont = love.graphics.newFont(self.iconFontPath, size + 1)
            font:setFallbacks(iconFont)
        end
        self.cache.fonts[key] = font
    end

    return self.cache.fonts[key]
end

function Assets:image(path, filter)
    if not self.cache.images[path] then
        local img = love.graphics.newImage(path)
        if filter then
            img:setFilter(filter, filter)
        end
        self.cache.images[path] = img
    end
    return self.cache.images[path]
end

function Assets:sound(path, sourceType)
    sourceType = sourceType or "static"
        local key = path .. ":" .. sourceType
        if not self.cache.audio[key] then
            self.cache.audio[key] = love.audio.newSource(path, sourceType)
        end
        return self.cache.audio[key]
end

return Assets
