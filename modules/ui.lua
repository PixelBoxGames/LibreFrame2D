local themes = require("LibreFrame.modules.themes")

local UI = {
    core = nil,
    theme = nil,
    mouse = { x = 0, y = 0, down = false, clicked = false },
    layout = nil,
    activeItem = nil,
    focusedInput = nil, -- ID активного поля ввода
    openDropdown = nil, -- Данные открытого списка (чтобы рисовать поверх всего)
    cursorTimer = 0
}

UI.inputBuffers = {}

function UI:init(core)
    self.core = core
    if core.events then
        core.events:on("theme_changed", function()
            self.theme = themes.loaded[themes.current] or themes.loaded[themes.fallback]
        end)
    end
end

function UI:update(dt)
    self.mouse.x, self.mouse.y = love.mouse.getPosition()
    local isDown = love.mouse.isDown(1)
    self.mouse.clicked = isDown and not self.mouse.down
    self.mouse.down = isDown

    self.cursorTimer = (self.cursorTimer + dt) % 1
end

local function isHovered(mx, my, x, y, w, h)
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

function UI:beginWindow(title, x, y, w, h)
    local t = themes:get(windowBg)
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
    if self.openDropdown then
        local d = self.openDropdown
        local t = themes:get()
        local font = love.graphics.getFont()
        local itemH = t.itemHeight
        local totalH = #d.options * itemH

        -- Фон выпадающего списка
        love.graphics.setColor(t.windowBg)
        love.graphics.rectangle("fill", d.x, d.y, d.w, totalH, t.radius, t.radius)
        love.graphics.setColor(t.border)
        love.graphics.rectangle("line", d.x, d.y, d.w, totalH, t.radius, t.radius)

        -- Пункты списка
        for i, opt in ipairs(d.options) do
            local iy = d.y + (i - 1) * itemH
            local itemHover = isHovered(self.mouse.x, self.mouse.y, d.x, iy, d.w, itemH)

            if itemHover or i == d.selected then
                love.graphics.setColor(itemHover and t.btn.standart.hover or t.btn.standart.active)
                love.graphics.rectangle("fill", d.x + 2, iy + 2, d.w - 4, itemH - 4, t.radius, t.radius)
            end

            love.graphics.setColor(t.text)
            love.graphics.print(opt, d.x + 8, math.floor(iy + (itemH - font:getHeight()) / 2))

            if itemHover and self.mouse.clicked then
                d.newSelection = i
            end
        end

        -- Закрыть при клике мимо
        if self.mouse.clicked and not isHovered(self.mouse.x, self.mouse.y, d.x, d.y - itemH, d.w, totalH + itemH) then
            self.openDropdown = nil
        end
    end

    self.layout = nil
    love.graphics.setColor(1, 1, 1, 1)
end


function UI:textinput(t)
    if self.focusedInput and self.inputBuffers[self.focusedInput] ~= nil then
        self.inputBuffers[self.focusedInput] = self.inputBuffers[self.focusedInput] .. t
    end
end

function UI:label(text, muted)
    assert(self.layout, "UI:label can be called in beginWindow/endWindow")
    local t = themes:get()


    local font = love.graphics.getFont()
    love.graphics.setColor(muted and t.textMuted or t.text)
    love.graphics.print(text, self.layout.x, self.layout.y)
    self.layout.y = self.layout.y + font:getHeight() + t.spacing
end

function UI:keypressed(key)
    if not self.focusedInput then return end

    if key == "backspace" then
        local text = self.inputBuffers[self.focusedInput] or ""
        -- Корректное удаление символов UTF-8 (для русского языка)
        local utf8 = require("utf8")
        local byteoffset = utf8.offset(text, -1)
        if byteoffset then
            self.inputBuffers[self.focusedInput] = string.sub(text, 1, byteoffset - 1)
        end
    elseif key == "return" or key == "escape" then
        self.focusedInput = nil
    end
end

function UI:input(id, text, placeholder, style)
    assert(self.layout, "UI:input can be called in beginWindow/endWindow")
    local t = themes:get()
    local s = t.input[style or "standart"] or t.input.standart
    local x, y, w, h = self.layout.x, self.layout.y, self.layout.w, t.itemHeight
    local hover = not self.openDropdown and isHovered(self.mouse.x, self.mouse.y, x, y, w, h)
    local isFocused = (self.focusedInput == id)

    if self.mouse.clicked then
        if hover then
            self.focusedInput = id
            self.inputBuffers[id] = text
            self.selectAll = false
        elseif isFocused then
            self.focusedInput = nil
            self.selectAll = false
        end
    end

    if isFocused then
        text = self.inputBuffers[id] or text
    end

    love.graphics.setColor(isFocused and s.bgFocus or s.bg)
    love.graphics.rectangle("fill", x, y, w, h, t.radius, t.radius)

    love.graphics.setColor(isFocused and s.borderFocus or s.border)
    love.graphics.rectangle("line", x, y, w, h, t.radius, t.radius)

    local font = love.graphics.getFont()
    local textY = math.floor(y + (h - font:getHeight()) / 2)
    local pad = 8

    love.graphics.setScissor(x + pad, y, w - pad * 2, h)
    if text ~= "" or isFocused then
        if isFocused and self.selectAll and text ~= "" then
            love.graphics.setColor(s.selection)
            love.graphics.rectangle("fill", x + pad, y + 4, font:getWidth(text), h - 8, 2, 2)
        end

        love.graphics.setColor(s.text)
        love.graphics.print(text, x + pad, textY)

        if isFocused and self.cursorTimer < 0.5 then
            local cursorX = x + pad + font:getWidth(text) + 2
            love.graphics.setColor(s.cursor)
            love.graphics.line(cursorX, y + 6, cursorX, y + h - 6)
        end
    elseif placeholder then
        love.graphics.setColor(s.placeholder)
        love.graphics.print(placeholder, x + pad, textY)
    end
    love.graphics.setScissor()

    self.layout.y = self.layout.y + h + t.spacing
    return text
end

function UI:dropdown(id, options, selectedIndex, style)
    assert(self.layout, "UI:dropdown can be called in beginWindow/endWindow")
    local t = themes:get()
    local styleName = style or "standart"
    local s = t.dropdown[styleName] or t.dropdown.standart
    local x, y, w, h = self.layout.x, self.layout.y, self.layout.w, t.itemHeight
    local hover = (not self.openDropdown or self.openDropdown.id == id) and isHovered(self.mouse.x, self.mouse.y, x, y, w, h)
    local isOpen = (self.openDropdown and self.openDropdown.id == id)

    if hover and self.mouse.clicked then
        if isOpen then
            self.openDropdown = nil
        else
            self.openDropdown = {
                id = id,
                x = x,
                y = y + h + 2,
                w = w,
                options = options,
                selected = selectedIndex,
                style = styleName
            }
        end
    end

    love.graphics.setColor(hover and s.hover or s.normal)
    love.graphics.rectangle("fill", x, y, w, h, t.radius, t.radius)
    love.graphics.setColor(isOpen and s.borderOpen or s.border)
    love.graphics.rectangle("line", x, y, w, h, t.radius, t.radius)

    local font = love.graphics.getFont()
    local currentText = options[selectedIndex] or "Выберите..."
    local textY = math.floor(y + (h - font:getHeight()) / 2)

    love.graphics.setColor(s.text)
    love.graphics.print(currentText, x + 8, textY)
    love.graphics.setColor(s.arrow)
    love.graphics.print(isOpen and "▲" or "▼", x + w - 20, textY)

    if isOpen and self.openDropdown and self.openDropdown.newSelection then
        selectedIndex = self.openDropdown.newSelection
        self.openDropdown = nil
    end

    self.layout.y = self.layout.y + h + t.spacing
    return selectedIndex
end

function UI:endWindow()
    if self.openDropdown then
        local d = self.openDropdown
        local t = themes:get()
        local s = t.dropdown[d.style or "standart"] or t.dropdown.standart
        local font = love.graphics.getFont()
        local itemH = t.itemHeight
        local totalH = #d.options * itemH

        love.graphics.setColor(s.listBg)
        love.graphics.rectangle("fill", d.x, d.y, d.w, totalH, t.radius, t.radius)
        love.graphics.setColor(s.borderOpen)
        love.graphics.rectangle("line", d.x, d.y, d.w, totalH, t.radius, t.radius)

        for i, opt in ipairs(d.options) do
            local iy = d.y + (i - 1) * itemH
            local itemHover = isHovered(self.mouse.x, self.mouse.y, d.x, iy, d.w, itemH)

            if itemHover or i == d.selected then
                love.graphics.setColor(itemHover and s.itemHover or s.itemActive)
                love.graphics.rectangle("fill", d.x + 2, iy + 2, d.w - 4, itemH - 4, t.radius, t.radius)
            end

            -- Для активного пункта в светлой теме делаем текст светлым (как на кнопках)
            if i == d.selected and not itemHover then
                love.graphics.setColor(t.btn.standart.textActive or s.text)
            else
                love.graphics.setColor(s.text)
            end
            love.graphics.print(opt, d.x + 8, math.floor(iy + (itemH - font:getHeight()) / 2))

            if itemHover and self.mouse.clicked then
                d.newSelection = i
            end
        end

        if self.mouse.clicked and not isHovered(self.mouse.x, self.mouse.y, d.x, d.y - itemH, d.w, totalH + itemH) then
            self.openDropdown = nil
        end
    end

    self.layout = nil
    love.graphics.setColor(1, 1, 1, 1)
end

function UI:button(text, style)
    assert(self.layout, "UI:button can be called in beginWindow/endWindow")

    local t = themes:get()
    local s = t.btn[style or "standart"] or t.btn.standart
    local x, y, w, h = self.layout.x, self.layout.y, self.layout.w, t.itemHeight
    local hover = isHovered(self.mouse.x, self.mouse.y, x, y, w, h)

    local bgColor = s.normal
    if hover then
        bgColor = self.mouse.down and s.active or s.hover
    end

    love.graphics.setColor(bgColor)
    love.graphics.rectangle("fill", x, y, w, h, t.radius, t.radius)

    love.graphics.setColor(t.border)
    love.graphics.rectangle("line", x, y, w, h, t.radius, t.radius)

    local font = love.graphics.getFont()
    love.graphics.setColor(s.text or t.text)
    love.graphics.print(
        text,
        math.floor(x + (w - font:getWidth(text)) / 2),
        math.floor(y + (h - font:getHeight()) / 2)
    )

    self.layout.y = self.layout.y + h + t.spacing
    return hover and self.mouse.clicked
end


function UI:checkbox(text, value, style)
    assert(self.layout, "UI:checkbox can be called in beginWindow/endWindow")

    local t = themes:get()
    local s = t.checkbox[style or "standart"] or t.checkbox.standart
    local boxSize = 22
    local x, y, w, h = self.layout.x, self.layout.y, self.layout.w, boxSize
    local hover = isHovered(self.mouse.x, self.mouse.y, x, y, w, h)

    if hover and self.mouse.clicked then
        value = not value
    end

    love.graphics.setColor(hover and s.boxHover or s.boxNormal)
    love.graphics.rectangle("fill", x, y, boxSize, boxSize, 4, 4)

    love.graphics.setColor(s.border or t.border)
    love.graphics.rectangle("line", x, y, boxSize, boxSize, 4, 4)

    if value then
        love.graphics.setColor(s.boxChecked or t.accent)
        love.graphics.rectangle("fill", x + 5, y + 5, boxSize - 10, boxSize - 10, 2, 2)
    end

    if text then
        local font = love.graphics.getFont()
        love.graphics.setColor(s.text or t.text)
        love.graphics.print(text, x + boxSize + 8, math.floor(y + (boxSize - font:getHeight()) / 2))
    end

    self.layout.y = self.layout.y + h + t.spacing
    return value
end

function UI:slider(text, value, min, max, style)
    assert(self.layout, "UI:slider can be called in beginWindow/endWindow")

    local t = themes:get()
    local s = t.slider[style or "standart"] or t.slider.standart
    local font = love.graphics.getFont()

    local range = max - min
    value = math.max(min, math.min(max, value))

    love.graphics.setColor(s.text or t.text)
    love.graphics.print(string.format("%s: %.0f", text, value), self.layout.x, self.layout.y)
    self.layout.y = self.layout.y + font:getHeight() + 4

    local x, y, w, h = self.layout.x, self.layout.y, self.layout.w, 16
    local hover = isHovered(self.mouse.x, self.mouse.y, x, y, w, h)

    if hover and self.mouse.down and not self.activeItem then
        self.activeItem = text
    end

    if self.activeItem == text then
        if self.mouse.down then
            local ratio = math.max(0, math.min(1, (self.mouse.x - x) / w))
            value = min + ratio * range
        else
            self.activeItem = nil
        end
    end

    love.graphics.setColor(s.track or s.thumbNormal)
    love.graphics.rectangle("fill", x, y, w, h, h / 2, h / 2)

    local fillW = (range > 0) and ((value - min) / range) * w or 0
    love.graphics.setColor(s.fill or t.accent)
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
