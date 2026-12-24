local systems = require("src/systems")
---@class Button
---@field x number
---@field y number
---@field text string
---@field sprite love.Image
---@field baseWidth number
---@field baseHeight number
---@field colour table
---@field func function
---@field hide boolean
local button = {}
button.__index = button

---@param x number
---@param y number
---@param func function
---@return Button
function button.new(x, y, sprite, text, func)
    local instance = setmetatable({}, button)
    instance.x = x
    instance.y = y
    instance.sprite = sprite
    instance.baseWidth = sprite:getWidth()
    instance.baseHeight = sprite:getHeight()
    instance.hide = false
    instance.colour = {1, 1, 1}
    instance.func = func or function () end
    instance.hide = false
    instance.text = text or ""
    return instance
end

---@return boolean
function button:checkPressed()
    if love.mouse.getX() >= self.x and love.mouse.getX() <= self.x + self.baseWidth then
        if love.mouse.getY() >= self.y and love.mouse.getY() <= self.y + self.baseHeight then
            self.colour = {0.7, 0.7, 0.7}
            return true
        end
    end
    
    self.colour = {1, 1, 1}
    return false
end

function button:activate()
    self.func(self)
end

function button:draw()
    if self.hide then
        return
    end

    love.graphics.setColor(unpack(self.colour))
    love.graphics.draw(self.sprite, self.x, self.y)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.print(self.text, (self.x + self.baseWidth / 2) - love.graphics.getFont():getWidth(self.text), self.y + love.graphics.getFont():getHeight(), 0, 2, 2)
    love.graphics.setColor(1, 1, 1)
end

return button