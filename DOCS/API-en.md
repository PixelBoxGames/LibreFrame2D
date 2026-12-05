# WORKING WITH THE API FOR LibreFrame2D


## Configurations

Configuration is needed to set up the window itself:
```lua
function love.conf(t)
    t.window.title = "LibreFrame2D Project"
    t.window.width = 1100
    t.window.height = 700
    t.window.resizable = true
    t.window.highdpi = true
    t.window.usedpiscale = true
end
```

## Main File

In the main file, we write all the logic. In the templates folder, there is a main.lua file whose contents include the core essential features of the framework:
```lua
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
            -- Input field
            UI:label(t:t("scene.input"))
            self.userName = UI:input("player_name", self.userName, t:t("scene.input"), "standart")

            -- Dropdown list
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
```

## Languages

A localization language is written as a Lua table. Example of Russian localization:
```lua
return {
    scene = {
        checker = "Переключатель",
        slider = "Полоска",
        title = "Ура тесты",
        lang_btn = "Сменить язык",
        theme_btn = "Сменить тему",
        favorite = "Любимое число",
        input = "Поле для ввода",
        danger = "Опасная красная кнопочка"
    }
}
```
To get text, we use the following function:
```lua
t:t("scene.title")
```
However, for this function to work, you need to write the following at the beginning of the file:
```lua
local Libre = require("LibreFrame")
```
and inside ```function Scene:enter()```, you need to write ```local t = Libre.i18n``` at the beginning.

## Themes

Themes work almost the same way as localization:
```lua
function Scene:enter()
  ...
  local s = Libre.themes
  ...
end
```
You only need to explicitly declare it like this if you are going to directly fetch a value via ```s:get("")``` or switch the theme via ```s:setTheme("")```, because the framework can automatically change everything needed on its own. It is enough to simply specify the style:

# UI and Its Usage

Basically, the interface works like this:
```lua
UI:type("text", values, "style")
```

## Buttons

Example:
```lua
UI:button(t:t("scene.theme_btn"), "standart")
```
1. text
2. style (mostly "standart")
For it to work, it is best to place the button inside an if statement, for example, like in the template for switching languages:
```lua
if UI:button(t:t("scene.lang_btn"), "standart") then
    local nextLang = (t.current == "ru") and "en" or "ru"
    t:setLocale(nextLang)
end
```
## Text

```lua
UI:label(t:t("scene.title"))
```
Everything is extremely simple.

## Checkbox

```lua
x = UI:checkbox(t:t("scene.checker"), x, "standart")
```
1. The x variable is needed here because the interface updates every frame, and x also makes it easier to get the result
2. Label text for the checkbox
3. x is used for reasons clear to you
4. Style

## Slider

```lua
x = UI:slider(t:t("scene.slider"), x, 0, 100, "standart")
```
1. x is needed for the same reason as before
2. Label text
3. x - starting number. It is better to define its value in advance
4. Min. number
5. Max. number
6. Style

## Dropdown List

```lua
self.selected = UI:dropdown("table", self.table, self.selected, "standart")
```
1. self.selected is used the same way as x
2. self.table and "table" - names of the options table
3. at the end - style
To add options, there must be a scene table at the beginning:
lua
local Scene = {
    ...
    selected = 1,
    table = { "1", "2", "3" }
    ...
}

## Input Field

>[!WARNING]
>The input field does not work in the most proper way
lua
```
self.userText = UI:input("player_name", self.userText, t:t("scene.input"), "standart")
```
How, where, and why to insert certain functions has been pointed out many times. I think you know what to do.

## Themes

``` lua
return {
    windowBg     = { 0.94, 0.95, 0.97, 0.96 },
    windowHeader = { 0.87, 0.89, 0.92, 1.00 },
    border       = { 0.75, 0.78, 0.84, 1.00 },
    accent       = { 0.20, 0.50, 0.88, 1.00 },
    text         = { 0.12, 0.14, 0.18, 1.00 },
    textMuted    = { 0.42, 0.45, 0.52, 1.00 },

    btn = {
        standart = {
            normal = { 0.85, 0.87, 0.91, 1.00 },
            hover  = { 0.78, 0.81, 0.87, 1.00 },
            active = { 0.18, 0.45, 0.75, 1.00 },
            text   = { 0.12, 0.14, 0.18, 1.00 },
            textActive = { 0.96, 0.97, 0.99, 1.00 },
        },
        primary = {
            normal = { 0.20, 0.50, 0.88, 1.00 },
            hover  = { 0.25, 0.56, 0.94, 1.00 },
            active = { 0.15, 0.40, 0.75, 1.00 },
            text   = { 0.96, 0.97, 0.99, 1.00 }
        },
        danger = {
            normal = { 0.88, 0.26, 0.26, 1.00 },
            hover  = { 0.94, 0.34, 0.34, 1.00 },
            active = { 0.72, 0.18, 0.18, 1.00 },
            text   = { 0.96, 0.97, 0.99, 1.00 }
        }
    },
    checkbox = {
        standart = {
            boxNormal   = { 0.85, 0.87, 0.91, 1.00 },
            boxHover    = { 0.78, 0.81, 0.87, 1.00 },
            boxChecked  = { 0.20, 0.50, 0.88, 1.00 },
            border      = { 0.70, 0.74, 0.80, 1.00 },
            checkColor  = { 0.96, 0.97, 0.99, 1.00 },
            text        = { 0.12, 0.14, 0.18, 1.00 }
        },
        danger = {
            boxNormal   = { 0.85, 0.87, 0.91, 1.00 },
            boxHover    = { 0.92, 0.82, 0.82, 1.00 },
            boxChecked  = { 0.88, 0.26, 0.26, 1.00 },
            border      = { 0.70, 0.74, 0.80, 1.00 },
            checkColor  = { 0.96, 0.97, 0.99, 1.00 },
            text        = { 0.12, 0.14, 0.18, 1.00 }
        }
    },

    slider = {
        standart = {
            track       = { 0.80, 0.83, 0.88, 1.00 },
            fill        = { 0.20, 0.50, 0.88, 1.00 },
            thumbNormal = { 0.98, 0.99, 1.00, 1.00 },
            thumbHover  = { 1.00, 1.00, 1.00, 1.00 },
            thumbActive = { 0.90, 0.94, 1.00, 1.00 },
            thumbBorder = { 0.20, 0.50, 0.88, 1.00 },
            text        = { 0.12, 0.14, 0.18, 1.00 },
            valueText   = { 0.42, 0.45, 0.52, 1.00 },
        },
        danger = {
            track       = { 0.80, 0.83, 0.88, 1.00 },
            fill        = { 0.88, 0.26, 0.26, 1.00 },
            thumbNormal = { 0.98, 0.99, 1.00, 1.00 },
            thumbHover  = { 1.00, 1.00, 1.00, 1.00 },
            thumbActive = { 0.98, 0.88, 0.88, 1.00 },
            thumbBorder = { 0.88, 0.26, 0.26, 1.00 },
            text        = { 0.12, 0.14, 0.18, 1.00 },
            valueText   = { 0.88, 0.26, 0.26, 1.00 },
        },
    },

        input = {
        standart = {
            bg          = { 0.98, 0.99, 1.00, 1.00 },
            bgFocus     = { 1.00, 1.00, 1.00, 1.00 },
            border      = { 0.75, 0.78, 0.84, 1.00 },
            borderFocus = { 0.20, 0.50, 0.88, 1.00 },
            text        = { 0.12, 0.14, 0.18, 1.00 },
            placeholder = { 0.52, 0.55, 0.62, 1.00 },
            selection   = { 0.20, 0.50, 0.88, 0.30 },
            cursor      = { 0.12, 0.14, 0.18, 1.00 }
        },
        danger = {
            bg          = { 0.99, 0.95, 0.95, 1.00 },
            bgFocus     = { 1.00, 0.98, 0.98, 1.00 },
            border      = { 0.88, 0.26, 0.26, 1.00 },
            borderFocus = { 0.94, 0.34, 0.34, 1.00 },
            text        = { 0.12, 0.14, 0.18, 1.00 },
            placeholder = { 0.75, 0.45, 0.45, 1.00 },
            selection   = { 0.88, 0.26, 0.26, 0.30 },
            cursor      = { 0.12, 0.14, 0.18, 1.00 }
        }
    },

    dropdown = {
        standart = {
            normal      = { 0.85, 0.87, 0.91, 1.00 },
            hover       = { 0.78, 0.81, 0.87, 1.00 },
            border      = { 0.75, 0.78, 0.84, 1.00 },
            borderOpen  = { 0.20, 0.50, 0.88, 1.00 },
            listBg      = { 0.98, 0.99, 1.00, 0.98 },
            itemHover   = { 0.85, 0.87, 0.91, 1.00 },
            itemActive  = { 0.20, 0.50, 0.88, 1.00 },
            text        = { 0.12, 0.14, 0.18, 1.00 },
            arrow       = { 0.42, 0.45, 0.52, 1.00 }
        },
        danger = {
            normal      = { 0.96, 0.86, 0.86, 1.00 },
            hover       = { 0.94, 0.78, 0.78, 1.00 },
            border      = { 0.88, 0.26, 0.26, 1.00 },
            borderOpen  = { 0.94, 0.34, 0.34, 1.00 },
            listBg      = { 0.99, 0.96, 0.96, 0.98 },
            itemHover   = { 0.96, 0.86, 0.86, 1.00 },
            itemActive  = { 0.88, 0.26, 0.26, 1.00 },
            text        = { 0.12, 0.14, 0.18, 1.00 },
            arrow       = { 0.88, 0.26, 0.26, 1.00 }
        }
    },


    radius       = 6,
    padding      = 12,
    spacing      = 8,
    itemHeight   = 34
}
```
This is an example of a light theme. Here you define what the colors should be, what paddings and border radiuses to use, and much more. As you can see, a "danger" subcategory is added to each category. You can create any subcategories; it is enough to replace "standart" with a custom "danger" when specifying the style.

# Camera, File Handling, Scenes

## ATTENTION!

Anything that has not been explained is in the testing stage and is recommended for testing purposes only!
