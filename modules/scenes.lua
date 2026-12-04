local Scenes = {
    core = nil,
    registered = {},
    current = nil,
    currentName = nil
}

function Scenes:init(core)
self.core = core
end

function Scenes:add(name, sceneTable)
assert(type(sceneTable) == "table", "Scene must be table!")
self.registered[name] = sceneTable
end

function Scenes:switch(name, args)
    local nextScene = self.registered[name]
    assert(nextScene, "Scene '" .. tostring(name) .. "' not found!")

    if self.current and type(self.current.exit) == "function" then
        self.current:exit()
    end

    self.current = nextScene
    self.currentName = name

    if type(self.current.enter) == "function" then
        self.current:enter(args)
    end

    if self.core then
        self.core.events:emit("scene_changed", name, args)
    end
end

function Scenes:update(dt)
    if self.current and type(self.current.update) == "function" then
        self.current:update(dt)
    end
end

function Scenes:draw()
    if self.current and type(self.current.draw) == "function" then
        self.current:draw()
    end
end

function Scenes:keypressed(key, scancode, isrepeat)
    if self.current and type(self.current.keypressed) == "function" then
        self.current:keypressed(key, scancode, isrepeat)
    end
end

return Scenes
