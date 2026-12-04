local Camera = {
    core = nil,
    x = 0,
    y = 0,
    zoom = 1,
    minZoom = 0.2,
    maxZoom = 5.0,
    rotation = 0,
    active = false
}

function Camera:init(core)
    self.core = core
end

function Camera:attach()
    assert(not self.active, "Camera:attach() вызван повторно без Camera:detach()!")
    self.active = true

    local W, H = love.graphics.getDimensions()
    love.graphics.push()
    love.graphics.translate(W / 2, H / 2)
    love.graphics.scale(self.zoom, self.zoom)
    love.graphics.rotate(self.rotation)
    love.graphics.translate(-self.x, -self.y)
end

function Camera:detach()
    assert(self.active, "Camera:detach() вызван без Camera:attach()!")
    self.active = false
    love.graphics.pop()
end

function Camera:zoomAt(factor, screenX, screenY)
    screenX = screenX or love.mouse.getX()
    screenY = screenY or love.mouse.getY()

    local wxBefore, wyBefore = self:toWorld(screenX, screenY)

    self.zoom = math.max(self.minZoom, math.min(self.maxZoom, self.zoom * factor))

    local wxAfter, wyAfter = self:toWorld(screenX, screenY)
    self.x = self.x + (wxBefore - wxAfter)
    self.y = self.y + (wyBefore - wyAfter)
end

function Camera:toWorld(screenX, screenY)
    local W, H = love.graphics.getDimensions()
    local dx = (screenX - W / 2) / self.zoom
    local dy = (screenY - H / 2) / self.zoom

    if self.rotation ~= 0 then
        local c, s = math.cos(-self.rotation), math.sin(-self.rotation)
        dx, dy = dx * c - dy * s, dx * s + dy * c
    end

    return dx + self.x, dy + self.y
end

function Camera:toScreen(worldX, worldY)
    local W, H = love.graphics.getDimensions()
    local dx = worldX - self.x
    local dy = worldY - self.y

    if self.rotation ~= 0 then
        local c, s = math.cos(self.rotation), math.sin(self.rotation)
        dx, dy = dx * c - dy * s, dx * s + dy * c
    end

    return dx * self.zoom + W / 2, dy * self.zoom + H / 2
end

function Camera:reset()
    self.x = 0
    self.y = 0
    self.zoom = 1
    self.rotation = 0
end

return Camera
