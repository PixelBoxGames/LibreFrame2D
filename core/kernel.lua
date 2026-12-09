local Events = require("LibreFrame2D.core.events")

local LibreCore = {
    version = "0.1.0",
    events = Events.new(),
    modules = {}
}

function LibreCore:register(name, module)
    assert(not self.modules[name], "Модуль '" .. name .. "' уже зарегистрирован!")
    self.modules[name] = module

    if type(module.init) == "function" then
        module:init(self)
    end

    self.events:emit("module_registered", name, module)
    return module
end

function LibreCore:get(name)
    return self.modules[name]
end

function LibreCore:update(dt)
    for _, mod in pairs(self.modules) do
        if type(mod.update) == "function" then
            mod:update(dt)
        end
    end
end
function LibreCore:draw()
    for _, mod in pairs(self.modules) do
        if type(mod.draw) == "function" then
            mod:draw()
        end
    end
end

return LibreCore
