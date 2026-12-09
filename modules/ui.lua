local themes = require("LibreFrame2D.modules.themes")

local UI = {
    core = nil,
    theme = nil,
    mouse = { x = 0, y = 0, down = false, clicked = false },
    layout = nil,
    activeItem = nil,
    focusedInput = nil, -- ID активного поля ввода
    openDropdown = nil, -- Данные открытого списка (чтобы рисовать поверх всего)
    cursorTimer = 0,

    -- Новые состояния:
    activeSplitter = nil,
    splitterHovered = false,
    scrollStates = {},
    activeScroll = nil,
    wheelDeltaY = 0
}


UI.inputBuffers = {}
UI.activeSplitter = nil
local cursorH = love.mouse.getSystemCursor("sizewe")
local cursorV = love.mouse.getSystemCursor("sizens")
local imageCache = {}

local function resolveImage(img)
    if type(img) == "string" then
        if not imageCache[img] then
            imageCache[img] = love.graphics.newImage(img)
        end
        return imageCache[img]
    end
    return img
end

local function drawIcon(icon, x, y, size, color)
    local img = resolveImage(icon)
    if not img then return 0 end

    local iw, ih = img:getDimensions()
    local scale = size / math.max(iw, ih)
    local drawW, drawH = iw * scale, ih * scale

    love.graphics.setColor(color or {1, 1, 1, 1})
    love.graphics.draw(img, math.floor(x), math.floor(y + (size - drawH) / 2), 0, scale, scale)
    return drawW
end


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

    if not self.splitterHovered and not self.activeSplitter then
        love.mouse.setCursor()
    end
    self.splitterHovered = false
end


local function isHovered(mx, my, x, y, w, h)
    if UI.activeScroll then
        local sc = UI.activeScroll
        if mx < sc.x or mx > sc.x + sc.w or my < sc.y or my > sc.y + sc.h then
            return false
        end
    end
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

function UI:label(text, muted, icon)
    assert(self.layout, "UI:label can be called in beginWindow/endWindow")
    local t = themes:get()
    local font = love.graphics.getFont()
    local textColor = muted and t.textMuted or t.text
    local textH = font:getHeight()

    local offsetX = 0
    if icon then
        local iconW = drawIcon(icon, self.layout.x, self.layout.y, textH, textColor)
        offsetX = iconW + 6 -- отступ между иконкой и текстом
    end

    love.graphics.setColor(textColor)
    love.graphics.print(text, self.layout.x + offsetX, self.layout.y)
    self.layout.y = self.layout.y + textH + t.spacing
end

function UI:splitter(id, orientation, pos, start, length, value, minVal, maxVal, invert)
    local t = themes:get()
    local s = t.splitter or {}
    local thickness = 8
    local half = thickness / 2

    local rx, ry, rw, rh
    if orientation == "vertical" then
        rx, ry, rw, rh = pos - half, start, thickness, length
    else
        rx, ry, rw, rh = start, pos - half, length, thickness
    end

    local mx, my = self.mouse.x, self.mouse.y
    local hover = (mx >= rx and mx <= rx + rw and my >= ry and my <= ry + rh)

    if hover and self.mouse.clicked and not self.activeSplitter then
        self.activeSplitter = {
            id = id,
            startMouse = (orientation == "vertical") and mx or my,
            startValue = value
        }
    end

    local isDragging = (self.activeSplitter and self.activeSplitter.id == id)
    if isDragging then
        if self.mouse.down then
            local curMouse = (orientation == "vertical") and mx or my
            local delta = curMouse - self.activeSplitter.startMouse
            if invert then delta = -delta end
            value = math.max(minVal, math.min(maxVal, self.activeSplitter.startValue + delta))
        else
            self.activeSplitter = nil
        end
    end

    if hover or isDragging then
        love.mouse.setCursor(orientation == "vertical" and cursorH or cursorV)
        self.splitterHovered = true
    end

    if isDragging then
        love.graphics.setColor(s.drag or t.accent)
    elseif hover then
        love.graphics.setColor(s.hover or t.accent)
    else
        love.graphics.setColor(s.line or t.border)
    end

    if orientation == "vertical" then
        love.graphics.rectangle("fill", pos - 1, start, 3, length)
    else
        love.graphics.rectangle("fill", start, pos - 1, length, 3)
    end

    return math.floor(value)
end

function UI:tabs(id, items, activeId, x, y, w, opts)
    opts = opts or {}
    local t = themes:get()
    local s = t.tabs or {}
    local style = opts.style or "document"
    local h = opts.height or (style == "document" and 28 or 24)
    local font = love.graphics.getFont()
    local mx, my = self.mouse.x, self.mouse.y
    local clicked = self.mouse.clicked

    love.graphics.setColor(s.barBg or t.windowHeader)
    love.graphics.rectangle("fill", x, y, w, h)
    love.graphics.setColor(s.border or t.border)
    love.graphics.line(x, y + h, x + w, y + h)

    if #items == 0 then
        return activeId, nil
    end

    local closedId = nil
    local curX = x + (style == "document" and 4 or 0)
    local equalW = math.floor(w / #items)

    love.graphics.setScissor(x, y, w, h)

    for i, item in ipairs(items) do
        local isActive = (item.id == activeId)
        local tabW
        if style == "panel" then
            tabW = (i == #items) and (w - curX + x) or equalW
        else
            local textW = font:getWidth(item.title)
            local iconSpace = item.color and 18 or 0
            local closeSpace = item.closable and 22 or 0
            tabW = textW + iconSpace + closeSpace + 20
        end

        local tabY = (style == "document") and (y + 2) or y
        local tabH = (style == "document") and (h - 2) or h
        local hover = (mx >= curX and mx <= curX + tabW and my >= tabY and my <= tabY + tabH)

        if isActive then
            love.graphics.setColor(s.tabActive or t.windowBg)
        elseif hover then
            love.graphics.setColor(s.tabHover or t.windowHeader)
        else
            love.graphics.setColor(s.tabNormal or t.windowHeader)
        end
        love.graphics.rectangle("fill", curX, tabY, tabW, tabH)

        love.graphics.setColor(s.border or t.border)
        love.graphics.rectangle("line", curX, tabY, tabW, tabH)

        if isActive then
            love.graphics.setColor(item.color or s.accent or t.accent)
            love.graphics.rectangle("fill", curX, tabY, tabW, 2)
        end

        local textX = curX + 10
        if item.color then
            local boxSize = 9
            love.graphics.setColor(item.color)
            love.graphics.rectangle("fill", textX, math.floor(tabY + (tabH - boxSize) / 2), boxSize, boxSize, 2, 2)
            textX = textX + boxSize + 7
        end

        love.graphics.setColor(isActive and (s.textActive or t.text) or (s.text or t.textMuted))
        local textY = math.floor(tabY + (tabH - font:getHeight()) / 2)
        love.graphics.print(item.title, textX, textY)

        local closeClicked = false
        if item.closable and style == "document" then
            local cx = curX + tabW - 18
            local cy = math.floor(tabY + (tabH - 14) / 2)
            local cHover = (mx >= cx and mx <= cx + 14 and my >= cy and my <= cy + 14)

            if cHover then
                love.graphics.setColor(s.closeHover or {0.88, 0.26, 0.22})
                love.graphics.rectangle("fill", cx, cy, 14, 14, 3, 3)
                love.graphics.setColor(1, 1, 1)
                if clicked then
                    closedId = item.id
                    closeClicked = true
                end
            else
                love.graphics.setColor(s.text or t.textMuted)
            end
            love.graphics.print("x", cx + 4, cy - 1)
        end

        if hover and clicked and not closeClicked then
            activeId = item.id
        end

        curX = curX + tabW + (style == "document" and 2 or 0)
    end

    love.graphics.setScissor()
    return activeId, closedId
end

function UI:wheelmoved(x, y)
    self.wheelDeltaY = self.wheelDeltaY + y
end

function UI:beginScroll(id, x, y, w, h, opts)
    opts = opts or {}
    local t = themes:get()
    local s = t.scroll or {}
    local pad = opts.padding or 8
    local barW = opts.scrollbarWidth or 10

    if not self.scrollStates[id] then
        self.scrollStates[id] = {
            offset = 0,
            contentHeight = 0,
            dragging = false,
            dragStartY = 0,
            dragStartOffset = 0
        }
    end

    local st = self.scrollStates[id]
    local mx, my = self.mouse.x, self.mouse.y
    local hover = (mx >= x and mx <= x + w and my >= y and my <= y + h)

    if hover and self.wheelDeltaY ~= 0 then
        st.offset = st.offset - self.wheelDeltaY * (opts.speed or 36)
        self.wheelDeltaY = 0
    end

    local maxScroll = math.max(0, st.contentHeight - h)
    st.offset = math.max(0, math.min(maxScroll, st.offset))

    love.graphics.setColor(opts.bg or s.bg or t.windowBg)
    love.graphics.rectangle("fill", x, y, w, h, t.radius, t.radius)

    love.graphics.setScissor(x, y, w, h)

    local prevLayout = self.layout
    local hasScrollbar = (st.contentHeight > h)
    local innerW = w - pad * 2 - (hasScrollbar and (barW + 4) or 0)

    self.activeScroll = {
        id = id,
        state = st,
        x = x,
        y = y,
        w = w,
        h = h,
        pad = pad,
        barW = barW,
        startY = y + pad - st.offset,
        prevLayout = prevLayout
    }

    self.layout = {
        x = x + pad,
        y = y + pad - st.offset,
        w = math.max(20, innerW)
    }
end

function UI:endScroll()
    local sc = self.activeScroll
    if not sc then return end

    local t = themes:get()
    local s = t.scroll or {}
    local st = sc.state
    st.contentHeight = (self.layout.y - sc.startY) + sc.pad

    love.graphics.setScissor()

    local maxScroll = math.max(0, st.contentHeight - sc.h)

    if maxScroll > 0 then
        local trackX = sc.x + sc.w - sc.barW - 2
        local trackY = sc.y + 2
        local trackH = sc.h - 4

        love.graphics.setColor(s.track or t.windowHeader)
        love.graphics.rectangle("fill", trackX, trackY, sc.barW, trackH, sc.barW / 2, sc.barW / 2)

        local ratio = sc.h / st.contentHeight
        local thumbH = math.max(24, math.floor(trackH * ratio))
        local scrollRatio = st.offset / maxScroll
        local thumbY = trackY + math.floor((trackH - thumbH) * scrollRatio)

        local mx, my = self.mouse.x, self.mouse.y
        local thumbHover = (mx >= trackX and mx <= trackX + sc.barW and my >= thumbY and my <= thumbY + thumbH)

        if thumbHover and self.mouse.clicked then
            st.dragging = true
            st.dragStartY = my
            st.dragStartOffset = st.offset
        end

        if st.dragging then
            if self.mouse.down then
                local travel = trackH - thumbH
                if travel > 0 then
                    local deltaY = my - st.dragStartY
                    st.offset = st.dragStartOffset + (deltaY / travel) * maxScroll
                    st.offset = math.max(0, math.min(maxScroll, st.offset))
                end
            else
                st.dragging = false
            end
        end

        love.graphics.setColor(st.dragging and (s.thumbActive or t.accent) or (thumbHover and (s.thumbHover or t.border) or (s.thumbNormal or t.border)))
        love.graphics.rectangle("fill", trackX, thumbY, sc.barW, thumbH, sc.barW / 2, sc.barW / 2)
    end

    love.graphics.setColor(s.border or t.border)
    love.graphics.rectangle("line", sc.x, sc.y, sc.w, sc.h, t.radius, t.radius)

    self.layout = sc.prevLayout
    self.activeScroll = nil
end

function UI:image(imgSource, w, h, align)
    assert(self.layout, "UI:image can be called in beginWindow/endWindow")
    local img = resolveImage(imgSource)
    if not img then return end

    local t = themes:get()
    local iw, ih = img:getDimensions()

    local drawW = w or self.layout.w
    local drawH = h or (ih * (drawW / iw))

    local drawX = self.layout.x
    if align == "center" then
        drawX = self.layout.x + (self.layout.w - drawW) / 2
    elseif align == "right" then
        drawX = self.layout.x + self.layout.w - drawW
    end

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(img, math.floor(drawX), math.floor(self.layout.y), 0, drawW / iw, drawH / ih)

    self.layout.y = self.layout.y + drawH + t.spacing
end


function UI:keypressed(key)
    if not self.focusedInput then return end

    if key == "backspace" then
        local text = self.inputBuffers[self.focusedInput] or ""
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
    local currentText = options[selectedIndex] or "Choose..."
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
function UI:button(text, style, icon)
    assert(self.layout, "UI:button can be called in beginWindow/endWindow")
    local t = themes:get()
    local s = t.btn[style or "standart"] or t.btn.standart
    local x, y, w, h = self.layout.x, self.layout.y, self.layout.w, t.itemHeight
    local hover = not self.openDropdown and isHovered(self.mouse.x, self.mouse.y, x, y, w, h)
    local active = hover and self.mouse.down

    love.graphics.setColor(active and s.active or (hover and s.hover or s.normal))
    love.graphics.rectangle("fill", x, y, w, h, t.radius, t.radius)
    love.graphics.setColor(s.border or t.border)
    love.graphics.rectangle("line", x, y, w, h, t.radius, t.radius)

    local font = love.graphics.getFont()
    local textW = font:getWidth(text)
    local textH = font:getHeight()
    local iconSize = math.floor(h * 0.6)
    local gap = (icon and text ~= "") and 6 or 0

    local img = resolveImage(icon)
    local iconW = 0
    if img then
        local iw, ih = img:getDimensions()
        iconW = iw * (iconSize / math.max(iw, ih))
    end

    local totalContentW = iconW + gap + textW
    local startX = math.floor(x + (w - totalContentW) / 2)
    local textY = math.floor(y + (h - textH) / 2)

    if img then
        drawIcon(img, startX, math.floor(y + (h - iconSize) / 2), iconSize, s.text or t.text)
    end

    if text ~= "" then
        love.graphics.setColor(s.text or t.text)
        love.graphics.print(text, startX + iconW + gap, textY)
    end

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
    assert(type(x) == "number" and type(y) == "number", "beginPanel: x and y must be numbers")
    assert(type(w) == "number" and type(h) == "number", "beginPanel: w and h must be numbers")

    local t = self.theme
    love.graphics.setColor(t.windowBg)
    love.graphics.rectangle("fill", x, y, w, h)
    love.graphics.setColor(t.border)
    love.graphics.rectangle("line", x, y, w, h)

    local offsetY = y + t.padding
    if title then
        local headerH = 26
        local innerW = math.max(0, w - 2)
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
