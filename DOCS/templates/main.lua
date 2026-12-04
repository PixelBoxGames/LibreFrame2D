local Libre = require("LibreCore")
local UI = Libre.ui

local x

local Scene = {
    tasks = {},
    statusText = ""
}

function Scene:enter()
    love.graphics.setFont(Libre.assets:font(15))
    local winW, winH = 480, 440

    function Scene:draw()
        local W, H = love.graphics.getDimensions()
        local UI = Libre.ui
        local t  = Libre.i18n
        local winX = math.floor((W - winW) / 2)
        local winY = math.floor((H - winH) / 2)
        love.graphics.clear(0.09, 0.10, 0.12)
        UI:beginWindow(t:t("scene.title"), winX, winY, winW, winH)
        if UI:button(t:t("scene.lang_btn")) then
            local nextLang = (t.current == "ru") and "en" or "ru"
            t:setLocale(nextLang)
        end
        y = UI:checkbox(t:t("scene.checker"), y)
        x = UI:slider(t:t("scene.slider"), x, 0, 100)
    end
end

function love.load()
    Libre.scenes:add("Scene", Scene)
    Libre.scenes:switch("Scene")
    x = 50
end

function love.update(dt)
    Libre:update(dt)
end

function love.draw()
    Libre:draw()
end
