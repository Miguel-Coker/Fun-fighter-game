local mod = {}

mod.tween = {}

mod.coroutine = {}
mod.coroutine.sleepingThreads = {}
mod.string = {}

---@class Vector2
---@field x number
---@field y number
mod.vector2 = {}
mod.vector2.__index = mod.vector2

---@class Joystick
---@field inputMap table
---@field base love.Joystick

mod.joystck = {}
mod.joystck._index = mod.joystck

---@return Joystick
function mod.joystck.new(loveJoystick)
    local joystick = setmetatable({}, mod.joystck)
    joystick.base = loveJoystick
    joystick.inputMap = nil
    return joystick
end



function mod.coroutine.update()
    local currTime = os.clock()

    for co, coData in pairs(mod.coroutine.sleepingThreads) do
        local sleepTime = coData[1]
        local coArgs = coData[2]

        if currTime >= sleepTime then
            mod.coroutine.sleepingThreads[co] = nil

            coroutine.resume(co, coArgs)
        end
    end
end

---@param seconds number
---@param coArgs any
function mod.coroutine.wait(seconds, coArgs)
    local time = os.clock() + seconds

    local co = coroutine.running()
    mod.coroutine.sleepingThreads[co] = {time, coArgs}

    coroutine.yield()
end

---@param x number
---@param y number
---@return Vector2
function mod.vector2.new(x, y)
    local vec2 = setmetatable({}, mod.vector2)
    vec2.x = x
    vec2.y = y
    return vec2
end

mod.table = {}

---@param tbl table
---@return table
function mod.table.clone(tbl)
    local newTable = {}

    for k, v in pairs(tbl) do
        newTable[k] = v
    end

    return newTable
end

---@param pos1 Vector2
---@param w1 number
---@param h1 number
---@param pos2 Vector2
---@param w2 number
---@param h2 number
---@return boolean
function mod.AABB(pos1, w1, h1, pos2, w2, h2)
    if pos1.x <= pos2.x + w2 and pos2.x <= pos1.x + w1 then
        if pos1.y <= pos2.y + h2 and pos2.y <= pos1.y + h1 then
            return true
        end
    end

    return false
end

---@param min number
---@param max number
---@param value number
function mod.clamp(min, max, value)
    return math.max(min, math.min(max, value))
end

---@param x1 number
---@param y1 number
---@param x2 number
---@param y2 number
---@return number
function mod.distance(x1, y1, x2, y2)
    local dx = x1 - x2
    local dy = y1 - y2

    return dx*dx + dy*dy
end

---@param value number
---@param target number
---@param speed number
---@return number
function mod.tween.lerp(value, target, speed)
    local dist = target - value
    
    return value + dist * speed
end

---@param start number
---@param amplitude number
---@param angle number
---@return number
function mod.tween.sine(start, amplitude, angle)
    return start + amplitude * math.sin(angle)
end

---@param min number
---@param max number
---@param value number
---@return boolean
function mod.between(min, max, value)
    if value <= max and value >= min then
        return true
    end

    return false
end

function mod.getScale()
    local sx = Camera.zoom * love.graphics.getWidth() / GameWidth
    local sy = Camera.zoom * love.graphics.getHeight() / GameHeight

    return sx, sy
end

---@param s string
---@param delimiter string
---@return string[]
function mod.string.split(s, delimiter)
	local result = {}
    for match in (s..delimiter):gmatch("(.-)"..delimiter) do
        table.insert(result, match)
    end
	return result
end

return mod