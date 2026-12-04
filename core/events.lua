local Events = {}
Events.__index = Events

function Events.new()
return setmetatable({ listeners = {} }, Events)
end

function Events:on(event, callback)
    if not self.listeners[event] then
        self.listeners[event] = {}
    end
    table.insert(self.listeners[event], callback)
    return callback
end

function Events:off(event, callback)
    local list = self.listeners[event]
    if not list then return end
        for i = #list, 1, -1 do
            if list[i] == callback then
                table.remove(list, i)
                break
            end
        end
end

function Events:emit(event, ...)
    local list = self.listeners[event]
    if not list then return end
        for _, callback in ipairs(list) do
            callback(...)
        end
end

return Events
