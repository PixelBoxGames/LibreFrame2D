local Libre = require("LibreFrame")
local UI = Libre.ui

local Scene = {
    tasks = {},
    statusText = "",
    userName = "",
    selectedNum = 1,
    numbers = { "1", "2", "3" }
}

function Scene:enter()
    love.graphics.setFont(Libre.assets:font(15))
    local winW, winH = 480, 520

    function Scene:draw()
        local W, H = love.graphics.getDimensions()
        local UI = Libre.ui
        local t  = Libre.i18n
        local s  = Libre.themes
        local winX = math.floor((W - winW) / 2)
        local winY = math.floor((H - winH) / 2)

        love.graphics.clear(0.09, 0.10, 0.12)

        UI:beginWindow(t:t("scene.title"), winX, winY, winW, winH)

            if UI:button(t:t("scene.lang_btn"), "standart") then
                local nextLang = (t.current == "ru") and "en" or "ru"
                t:setLocale(nextLang)
            end

            if UI:button(t:t("scene.theme_btn"), "standart") then
                local nextTheme = (s.current == "light") and "dark" or "light"
                s:setTheme(nextTheme)
            end

            UI:button(t:t("scene.danger"), "danger")

            y = UI:checkbox(t:t("scene.checker"), y, "standart")
            x = UI:slider(t:t("scene.slider"), x, 0, 100, "standart")
            -- Поле ввода
            UI:label(t:t("scene.input"))
            self.userName = UI:input("player_name", self.userName, t:t("scene.input"), "standart")

            -- Выпадающий список
            UI:label(t:t("scene.favorite"))
            self.selectedNum = UI:dropdown("numbers", self.numbers, self.selectedNum, "standart")

        UI:endWindow()
    end
end

function love.load()
    love.keyboard.setKeyRepeat(true)
    Libre.scenes:add("Scene", Scene)
    Libre.scenes:switch("Scene")
    x = 50
    y = false
end

function love.update(dt)
    Libre:update(dt)
end

function love.draw()
    Libre:draw()
end

function love.textinput(text)
    if Libre.ui.textinput then
        Libre.ui:textinput(text)
    end
end

function love.keypressed(key)
    if Libre.ui.keypressed then
        Libre.ui:keypressed(key)
    end
end
