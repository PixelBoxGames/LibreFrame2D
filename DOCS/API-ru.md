# РАБОТА С API ДЛЯ LibreFrame2D
## Конфигурации
Конфигурация нужна для настройки самого окна:
``` lua
function love.conf(t)
    t.window.title = "LibreFrame2D Project"
    t.window.width = 1100
    t.window.height = 700
    t.window.resizable = true
    t.window.highdpi = true
    t.window.usedpiscale = true
end
```
> [!NOTICE] Проект быстро развивается, и примеры из данной документации могут устаревать. Если это критично, то все будет исправлено
## Основной файл
В основном файле мы и прописываем всю логику. В папке для шаблонов лежит файл main.lua, содержимое которое имеет основные важные фишки фреймворка - 
``` lua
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
```
## Языки
Язык для локализации пишется в виде таблицы на языке Lua. Пример русского языка -
``` lua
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
Для получения текста мы используем данную функцию -
``` lua
t:t("scene.title")
```
Но что бы данная функция сработала, нужно в начале файла прописать - 
``` lua
local Libre = require("LibreFrame")
```
а в ```lua function Scene:enter() ``` нужно в начале прописать ```lua local t  = Libre.i18n ```
## Темы
Темы работают практически так же, как и локализация :
```lua
function Scene:enter()
  ...
  local s = Libre.themes
  ...
end
 ```
Так явно стоит прописывать только если вы будете напрямую брать перевод через ```lua s:get("") ``` или меняете тему через ```lua s:setTheme("") ```, ведь фреймворк умеет самостоятельно менять все, что нужно. Достаточно лишь прописать стиль :
# UI и его использование
В основном интерфейс работает так :
```lua
UI:type("text", values, "style")
```
## Кнопки
Пример -
```lua
UI:button(t:t("scene.theme_btn"), "standart", "assets/icons/person.png")
```
1) текст
2) стиль(в основном "standart")
3) изображение(по желанию)
Для того что бы оно работало, лучше вставить кнопку в функцию, например как в шаблоне для смены языка :
```lua
if UI:button(t:t("scene.lang_btn"), "standart", "assets/icons/person.png") then
    local nextLang = (t.current == "ru") and "en" or "ru"
    t:setLocale(nextLang)
end
```
## Текст
```lua
UI:label(t:t("scene.title"), "assets/images/icon.png")
```
Все крайне просто, текст и изображение по желанию.
## Переключатель
```lua
x = UI:checkbox(t:t("scene.checker"), x, "standart")
```
1) Переменная X здесь нужна из-за того, что интерфейс обновляется каждый кадр, а так же X облегчает получение результата
2) Название-приписка для переключателя
3) X используется по ясным вам причинам
4) Стиль
## Слайдер
```lua
x = UI:slider(t:t("scene.slider"), x, 0, 100, "standart")
```
1) X нужен по той же причине что и раньше
2) Название-приписка
3) X - стартовое число. Лучше заранее прописать ее значение
4) Мин. число
5) Макс. число
6) Стиль
## Выпадающий список
```lua
self.selected = UI:dropdown("table", self.table, self.selected, "standart")
```
1) self.selected используется так же как и X
2) self.table и "table" - названия таблицы вариантов
3) в конце - стиль

Что бы добавить варианты, в начале должна быть таблица-сцена :
```lua
local Scene = {
    ...
    selected = 1,
    table = { "1", "2", "3" }
    ...
}
```
## Поле ввода 
> [!WARNING]
> Поле ввода работает не самым должным способом
```lua
self.userText = UI:input("player_name", self.userText, t:t("scene.input"), "standart")
```
Как, куда и зачем вставлять те или иные функции было обозначено много раз. Думаю вы понимаете что делать.
# Темы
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
Это пример светлой темы. Тут пишется то, какой должен быть цвет, какие отступы и округления и многое другое. Как вы можете видеть, в каждой категории добавлена подкатегория "danger". Вы можете создавать любые подкатегории, достаточно заменить в вводе стиля "standart" на условный "danger"
## Перегородки
Перегородки здесь крайне функциональные детали интерфейса. Их размеры можно менять простым перетягиванием
```lua
x = UI:splitter(id, orientation, pos, start, length, value, minVal, maxVal, invert)
```
## Вкладки
Вкладки работают почти как вкладки в браузерах, проводниках как Nautilus и других приложениях
```lua
activeId, closedId = UI:tabs(id, items, activeId, x, y, w, opts)
```
Что бы все работало, нужно сначала в виде таблицы внутри сцены прописать вкладки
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
## Скролл-фреймы
Скролл фреймы позволяют хранить большое кол-во компонентов, для достижения которых достаточно лишь использовать колесо мыши
```lua
UI:beginScroll(id, x, y, w, h, opts)
... кнопки, переключатели и тд ...
UI:endScroll()
```
## Изображения
Вы можете отображать практически любые изображения. Достаточно прописать путь, размеры и как разместить. например, в шаблоне использована иконка расположенная по середине с размерам 120x120
```lua
UI:image("assets/images/icon.png", 120, 120, "center")
```
# Камера, работа с файлами, сцены
## ВНИМАНИЕ!
То, что не было объясненно, находится в стадии тестирования и рекомендуется к использованию только для тестов!
