local Input = {
    core = nil,
    bindings = {},
    state = {},
    prev = {}
}

function Input:init(core)
    self.core = core
end

function Input:bind(action, keys)
    self.bindings[action] = type(keys) == "table" and keys or { keys }
    self.state[action] = false
    self.prev[action] = false
end

function Input:down(action)
    return self.state[action] == true
end

function Input:pressed(action)
    return self.state[action] == true and self.prev[action] == false
end

function Input:released(action)
    return self.state[action] == false and self.prev[action] == true
end

function Input:update(dt)
    for action, keys in pairs(self.bindings) do
        self.prev[action] = self.state[action] or false
        local isDown = false

        for _, key in ipairs(keys) do
            if key:match("^mouse:") then
                local btn = tonumber(key:match("^mouse:(%d+)"))
                if btn and love.mouse.isDown(btn) then
                    isDown = true
                    break
                end
            else
                if love.keyboard.isDown(key) then
                    isDown = true
                    break
                end
            end
        end

        self.state[action] = isDown
    end
end

return Input
