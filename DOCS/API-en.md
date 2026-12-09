
WORKING WITH THE LibreFrame2D API


# Configuration

Configuration is used to set up the application window itself:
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
[!NOTICE] The project is developing rapidly, and examples from this documentation may become outdated. If critical, everything will be fixed.

# Main File

The main file is where all the logic is written. Inside the templates folder, there is a main.lua file containing the core key features of the framework:
```lua
local Libre = require("LibreFrame2D")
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

# Languages

A localization language is written as a Lua table. Example of a language file:
```lua
return {
    scene = {
        checker = "Toggle",
        slider = "Slider",
        title = "Yay tests",
        lang_btn = "Change language",
        theme_btn = "Change theme",
        favorite = "Favorite number",
        input = "Input field",
        danger = "Dangerous red button"
    }
}
```
To retrieve text, use the following function:
```lua
t:t("scene.title")
```
For this function to work, you must add the following at the top of the file:
```lua
local Libre = require("LibreFrame")
```
And at the beginning of function Scene:enter(), add local t = Libre.i18n.

# Themes

Themes work almost identically to localization:
```lua
function Scene:enter()
  ...
  local s = Libre.themes
  ...
end
```
You only need to declare this explicitly if you are directly fetching theme properties via ```s:get("")``` or changing the theme via ```s:setTheme("")```, because the framework automatically handles theme switching everywhere else. You only need to specify the style:

# UI and Its Usage

In general, the interface works like this:
```lua
UI:type("text", values, "style")
```

## Buttons

Example:
```lua
UI:button(t:t("scene.theme_btn"), "standart", "assets/icons/person.png")
```
1. Text
2. Style (mostly "standart")
3. Image (optional)
To make it perform an action, wrap the button in an if statement, such as in the language-switching template:
```lua
if UI:button(t:t("scene.lang_btn"), "standart", "assets/icons/person.png") then
    local nextLang = (t.current == "ru") and "en" or "ru"
    t:setLocale(nextLang)
end
```

## Label

```lua
UI:label(t:t("scene.title"), "assets/images/icon.png")
```
Very straightforward—text and an optional image.

## Checkbox

```lua
x = UI:checkbox(t:t("scene.checker"), x, "standart")
```
1. The variable x is needed here because the UI updates every frame, and x makes it easy to store and retrieve the state
2. Label text for the checkbox
3. x (current boolean value)
4. Style

## Slider

```lua
x = UI:slider(t:t("scene.slider"), x, 0, 100, "standart")
```
1. x is needed for the same reason as before
2. Label text
3. x — starting number (best to initialize its value beforehand)
4. Minimum value
5. Maximum value
6. Style

## Dropdown List

```lua
self.selected = UI:dropdown("table", self.table, self.selected, "standart")
```
1. self.selected is used the same way as x
2. "table" (unique ID) and self.table (array of options)
3. Style at the end
To add options, define them in the scene table at the start:
```lua
local Scene = {
    ...
    selected = 1,
    table = { "1", "2", "3" }
    ...
}
```

## Input Field

> [!WARNING]
> The input field does not work in the most optimal way.

```lua
self.userText = UI:input("player_name", self.userText, t:t("scene.input"), "standart")
```
How, where, and why to place these functions has been covered multiple times, so you should have a clear idea of what to do.

## Themes

```lua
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
This is an example of a light theme. It defines colors, padding, corner radius, and more. As you can see, a "danger" subcategory is added to each widget category. You can create any custom subcategories—just replace "standart" with your custom name (like "danger") when passing the style argument.

## Splitters

Splitters are highly functional UI elements whose positions/sizes can be adjusted simply by dragging:
```lua
x = UI:splitter(id, orientation, pos, start, length, value, minVal, maxVal, invert)
```
## Tabs

Tabs work almost like tabs in web browsers, file managers like Nautilus, and other applications:
```lua
activeId, closedId = UI:tabs(id, items, activeId, x, y, w, opts)
```
To make it work, first define the tabs as a table inside the scene:
```lua
local Scene = {
  ...
  tabs = {
      { id = "first", title = "1", color = {0.22, 0.56, 0.96} },
      { id = "second",  title = "2", color = {0.22, 0.72, 0.42} }
  },
  ...
}
```
## Scroll Frames

Scroll frames allow you to hold a large number of components that can be navigated simply by using the mouse wheel:
```lua
UI:beginScroll(id, x, y, w, h, opts)
-- ... buttons, checkboxes, etc. ...
UI:endScroll()
```

## Images

You can display almost any image. Just specify the path, dimensions, and alignment. For example, the template uses a centered 120×120 icon:
```lua
UI:image("assets/images/icon.png", 120, 120, "center")
```

# Camera, File Handling, Scenes


## ATTENTION!

Anything that has not been explained here is currently in testing and is recommended for experimental use only!
