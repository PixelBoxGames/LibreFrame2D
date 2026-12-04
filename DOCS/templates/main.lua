local Libre = require("LibreCore")

local Scene = {
    tasks = {},
    statusText = ""
}

function Scene:enter()
    love.graphics.setFont(Libre.assets:font(15))
    function Scene:draw()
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
        end
    end
end

function love.load()
    Libre.scenes:add("Scene", Scene)
    Libre.scenes:switch("Scene")
end

function love.update(dt)
    Libre:update(dt)
end

function love.draw()
    Libre:draw()
end
