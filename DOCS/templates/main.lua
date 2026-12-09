local Libre = require("LibreFrame2D")
local UI = Libre.ui
local t  = Libre.i18n
local Scene = {
    tasks = {},
    statusText = "",
    userName = "",
    selectedNum = 1,
    numbers = { "1", "2", "3" },

    winW = 480,
    winH = 540,
    activeTab = "general",
    tabs = {
        { id = "general", title = "Main", color = {0.22, 0.56, 0.96} },
        { id = "scroll",  title = "Test", color = {0.22, 0.72, 0.42} }
    },
    extraChecks = { true, false, true, false, true, false, true, false }
}

function Scene:enter()
    love.graphics.setFont(Libre.assets:font(15))

    function Scene:draw()
        local W, H = love.graphics.getDimensions()
        local UI = Libre.ui
        local s  = Libre.themes

        self.winW = math.max(340, math.min(self.winW, W - 40))
        local winH = math.min(self.winH, H - 40)

        local winX = math.floor((W - self.winW) / 2)
        local winY = math.floor((H - winH) / 2)

        love.graphics.clear(0.09, 0.10, 0.12)

        UI:beginWindow(t:t("scene.title"), winX, winY, self.winW, winH)

        local tabX = UI.layout.x
        local tabY = UI.layout.y
        local tabW = UI.layout.w
        local tabH = 28

        self.activeTab = UI:tabs("demo_tabs", self.tabs, self.activeTab, tabX, tabY, tabW, {
            style = "panel",
            height = tabH
        })

        local scrollY = tabY + tabH + 8
        local scrollH = (winY + winH - 12) - scrollY

        UI:beginScroll("demo_scroll", tabX, scrollY, tabW, scrollH, { padding = 6 })

        if self.activeTab == "general" then
            UI:image("assets/images/icon.png", 120, 120, "center")

            if UI:button(t:t("scene.lang_btn"), "standart", "assets/images/person.png") then
                local nextLang = (t.current == "ru") and "en" or "ru"
                t:setLocale(nextLang)
            end

            if UI:button(t:t("scene.theme_btn"), "standart", "assets/images/person.png") then
                local nextTheme = (s.current == "light") and "dark" or "light"
                s:setTheme(nextTheme)
            end

            UI:button(t:t("scene.danger"), "danger", "assets/images/danger.png")

            y = UI:checkbox(t:t("scene.checker"), y, "standart")
            x = UI:slider(t:t("scene.slider"), x, 0, 100, "standart")

            UI:label(t:t("scene.input"))
            self.userName = UI:input("player_name", self.userName, t:t("scene.input"), "standart")

            UI:label(t:t("scene.favorite"))
            self.selectedNum = UI:dropdown("numbers", self.numbers, self.selectedNum, "standart")
        else
            UI:label("ScrollFrame Demo (крутите колесико):", true)

            for i = 1, #self.extraChecks do
                self.extraChecks[i] = UI:checkbox("Option item #" .. i, self.extraChecks[i], "standart")
            end

            for i = 1, 6 do
                UI:button("Action Button #" .. i, "standart")
            end
        end

        UI:endScroll()
        UI:endWindow()

        local oldW = self.winW
        local newRight = UI:splitter("win_resize_w", "vertical", winX + self.winW, winY, winH, winX + self.winW, winX + 340, W - 20, false)
        local delta = newRight - (winX + oldW)
        if delta ~= 0 then
            self.winW = math.max(340, math.min(W - 40, oldW + delta * 2))
        end
    end
end

function love.load()
    love.window.setMode(900, 650, { resizable = true })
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
    Libre.ui.wheelDeltaY = 0
end

function love.wheelmoved(x, y)
    if Libre.ui.wheelmoved then
        Libre.ui:wheelmoved(x, y)
    end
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
