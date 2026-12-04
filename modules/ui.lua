local UI = {
    core = nil,
    theme = {
        windowBg     = { 0.13, 0.14, 0.17, 0.95 },
        windowHeader = { 0.18, 0.20, 0.25, 1.00 },
        border       = { 0.28, 0.30, 0.36, 1.00 },
        btnNormal    = { 0.22, 0.25, 0.31, 1.00 },
        btnHover     = { 0.29, 0.33, 0.42, 1.00 },
        btnActive    = { 0.18, 0.45, 0.75, 1.00 },
        accent       = { 0.25, 0.55, 0.90, 1.00 },
        text         = { 0.92, 0.93, 0.95, 1.00 },
        textMuted    = { 0.60, 0.63, 0.70, 1.00 },
        radius       = 6,
        padding      = 12,
        spacing      = 8,
        itemHeight   = 34
    },
    mouse = { x = 0, y = 0, down = false, clicked = false },
    layout = nil
}

function UI:init(core)
    self.core = core
end

function UI:update(dt)
    self.mouse.x, self.mouse.y = love.mouse.getPosition()
    local isDown = love.mouse.isDown(1)
    self.mouse.clicked = isDown and not self.mouse.down
    self.mouse.down = isDown
end

local function isHovered(mx, my, x, y, w, h)
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

function UI:beginWindow(title, x, y, w, h)
    local t = self.theme
    love.graphics.setColor(t.windowBg)
    love.graphics.rectangle("fill", x, y, w, h, t.radius, t.radius)
    love.graphics.setColor(t.border)
    love.graphics.rectangle("line", x, y, w, h, t.radius, t.radius)

    local headerH = 32
    love.graphics.setColor(t.windowHeader)
    love.graphics.rectangle("fill", x, y, w, headerH, t.radius, t.radius)

    love.graphics.setColor(t.text)
    local font = love.graphics.getFont()
    love.graphics.setColor(t.text)
    local font = love.graphics.getFont()
    love.graphics.print(title, math.floor(x + t.padding), math.floor(y + (headerH - font:getHeight()) / 2))



    self.layout = {
        x = x + t.padding,
        y = y + headerH + t.padding,
        w = w - t.padding * 2
    }
end

function UI:endWindow()
    self.layout = nil
    love.graphics.setColor(1, 1, 1, 1)
end

function UI:label(text, muted)
    assert(self.layout, "UI:label can be called in beginWindow/endWindow")
    local t = self.theme
    local font = love.graphics.getFont()
    love.graphics.setColor(muted and t.textMuted or t.text)
    love.graphics.print(text, self.layout.x, self.layout.y)
    self.layout.y = self.layout.y + font:getHeight() + t.spacing
end

function UI:button(text)
    assert(self.layout, "UI:button can be called in beginWindow/endWindow")
    local t = self.theme
    local x, y, w, h = self.layout.x, self.layout.y, self.layout.w, t.itemHeight
    local hover = isHovered(self.mouse.x, self.mouse.y, x, y, w, h)

    if hover and self.mouse.down then
        love.graphics.setColor(t.btnActive)
        elseif hover then
            love.graphics.setColor(t.btnHover)
        else
            love.graphics.setColor(t.btnNormal)
        end

        love.graphics.rectangle("fill", x, y, w, h, t.radius, t.radius)
            love.graphics.setColor(t.border)
            love.graphics.rectangle("line", x, y, w, h, t.radius, t.radius)
            local font = love.graphics.getFont()
            local textW = font:getWidth(text)
            local textH = font:getHeight()
            love.graphics.setColor(t.text)
            love.graphics.print(text, math.floor(x + (w - textW) / 2), math.floor(y + (h - textH) / 2))


            self.layout.y = self.layout.y + h + t.spacing
            return hover and self.mouse.clicked
end

function UI:checkbox(text, value)
    assert(self.layout, "UI:checkbox can be called in beginWindow/endWindow")
    local t = self.theme
    local font = love.graphics.getFont()
    local boxSize = 22
    local x, y, w, h = self.layout.x, self.layout.y, self.layout.w, boxSize
    local hover = isHovered(self.mouse.x, self.mouse.y, x, y, w, h)

    if hover and self.mouse.clicked then
        value = not value
    end

    love.graphics.setColor(hover and t.btnHover or t.btnNormal)
    love.graphics.rectangle("fill", x, y, boxSize, boxSize, 4, 4)
    love.graphics.setColor(t.border)
    love.graphics.rectangle("line", x, y, boxSize, boxSize, 4, 4)

    if value == true then
        love.graphics.setColor(t.accent)
        love.graphics.rectangle("fill", x + 5, y + 5, boxSize - 10, boxSize - 10, 2, 2)
    end

    if text then
        love.graphics.setColor(t.text)
        local textX = x + boxSize + 8
        local textY = math.floor(y + (boxSize - font:getHeight()) / 2)
        love.graphics.print(text, textX, textY)
    end

    self.layout.y = self.layout.y + h + t.spacing
    return value
end

function UI:slider(text, value, min, max)
    assert(self.layout, "UI:slider can be called in beginWindow/endWindow")
    local t = self.theme
    local font = love.graphics.getFont()

    local range = max - min
    value = math.max(min, math.min(max, value))

    love.graphics.setColor(t.text)
    love.graphics.print(string.format("%s: %.0f", text, value), self.layout.x, self.layout.y)
    self.layout.y = self.layout.y + font:getHeight() + 4

    local x, y, w, h = self.layout.x, self.layout.y, self.layout.w, 16
    local hover = isHovered(self.mouse.x, self.mouse.y, x, y, w, h)
    local id = text

    if hover and self.mouse.down and not self.activeItem then
        self.activeItem = id
    end

    if self.activeItem == id then
        if self.mouse.down then
            local ratio = math.max(0, math.min(1, (self.mouse.x - x) / w))
            value = min + ratio * range
        else
            self.activeItem = nil
        end
    end

    love.graphics.setColor(t.btnNormal)
    love.graphics.rectangle("fill", x, y, w, h, h / 2, h / 2)

    -- Отрисовка заполненной части
    local fillW = (range > 0) and ((value - min) / range) * w or 0
    love.graphics.setColor(t.accent)
    love.graphics.rectangle("fill", x, y, fillW, h, h / 2, h / 2)

    self.layout.y = self.layout.y + h + t.spacing
    return value
end


function UI:beginPanel(title, x, y, w, h)
assert(type(x) == "number" and type(y) == "number", "beginPanel: x и y должны быть числами")
assert(type(w) == "number" and type(h) == "number", "beginPanel: w и h должны быть числами")

local t = self.theme
love.graphics.setColor(t.windowBg)
love.graphics.rectangle("fill", x, y, w, h)
love.graphics.setColor(t.border)
love.graphics.rectangle("line", x, y, w, h)

local offsetY = y + t.padding
if title then
    local headerH = 26
    local innerW = math.max(0, w - 2) -- Защита от отрицательной ширины
    local innerH = math.max(0, math.min(headerH, h - 2))

    love.graphics.setColor(t.windowHeader)
    love.graphics.rectangle("fill", x + 1, y + 1, innerW, innerH)
    love.graphics.setColor(t.border)
    love.graphics.line(x, y + headerH, x + w, y + headerH)

    love.graphics.setColor(t.text)
    local font = love.graphics.getFont()
    love.graphics.print(title, math.floor(x + 8), math.floor(y + (headerH - font:getHeight()) / 2))
    offsetY = y + headerH + 8
    end

    self.layout = {
        x = x + 8,
        y = offsetY,
        w = math.max(0, w - 16)
    }
    end


    function UI:endPanel()
    self.layout = nil
    love.graphics.setColor(1, 1, 1, 1)
    end

    -- Компактная кнопка для верхней панели инструментов
    function UI:toolButton(text, x, y, w, h, active)
    local t = self.theme
    local hover = isHovered(self.mouse.x, self.mouse.y, x, y, w, h)

    if active or (hover and self.mouse.down) then
        love.graphics.setColor(t.btnActive)
        elseif hover then
            love.graphics.setColor(t.btnHover)
            else
                love.graphics.setColor(t.btnNormal)
                end

                love.graphics.rectangle("fill", x, y, w, h, 3, 3)
                love.graphics.setColor(t.border)
                love.graphics.rectangle("line", x, y, w, h, 3, 3)

                local font = love.graphics.getFont()
                love.graphics.setColor(t.text)
                love.graphics.print(
                    text,
                    math.floor(x + (w - font:getWidth(text)) / 2),
                                    math.floor(y + (h - font:getHeight()) / 2)
                )

                return hover and self.mouse.clicked
                end


return UI
