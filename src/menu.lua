local menu = {}

local button = require("src.button")
local systems= require("src/systems")

local function adjustButtons()
    local windowWidth = love.graphics.getWidth()
    local windowHeight = love.graphics.getHeight()

    menu.settings.toggleFullscreen.x = windowWidth / 2 - menu.sprites.base:getHeight()
    menu.settings.toggleFullscreen.y = windowHeight / 2 - 94

    menu.settings.exit.x = windowWidth / 2 - menu.sprites.base:getWidth() / 2
    menu.settings.exit.y = windowHeight / 2

    menu.main.start.x = windowWidth / 2 - 60
    menu.main.start.y = windowHeight / 4

    menu.main.player2.x = windowWidth / 2 - 60
    menu.main.player2.y = windowHeight / 4 + 100
end

local function player2(self)
    GameStates.play = true
    self.hide = true
    menu.main.start.hide = true
    GameStates.player2 = true

    if love.joystick.getJoystickCount() == 0 then
        error("Gamepad required for 2 player mode")
    end

    ---@type Joystick[]
    Joysticks = {}

    for _, j in ipairs(love.joystick.getJoysticks()) do
        local joystick = systems.joystck.new(j)
      
        if j:getName():find("Nintendo") then
            joystick.inputMap = JoystickMaps.nintendo
        else
            joystick.inputMap = JoystickMaps.xbox
        end

        table.insert(Joysticks, joystick)
    end
end

---@param self Button
local function multiplayerMode(self)
    self.hide = true
    GameStates.multiplayer = true
end

function menu.load()
    menu.sprites = {
        --[[play = love.graphics.newImage("sprites/buttons/play.png"),
        settings = love.graphics.newImage("sprites/buttons/settings.png"),
        --pause = love.graphics.newImage("sprites/buttons/pause.png"),
        exit = love.graphics.newImage("sprites/buttons/exit.png"),
        fullscreen = love.graphics.newImage("sprites/buttons/fullscreen.png"),
        player2 = love.graphics.newImage("sprites/buttons/2player.png"),]]
        base = love.graphics.newImage("sprites/buttons/base.png")
    }
    menu.buttonFont = love.graphics.newFont("font/Mortal Kombat 3 Regular.ttf")
    love.graphics.setFont(menu.buttonFont)

    local windowWidth = love.graphics.getWidth()
    local windowHeight = love.graphics.getHeight()
    
    menu.main = {
        settings = button.new(40, 0, menu.sprites.base, "Settings", function() 
                GameStates.settings = not GameStates.settings 
                GameStates.pause = not GameStates.pause 
                
                if menu.selectedMenu == menu.settings then
                    menu.selectedMenu = menu.main
                else
                    menu.selectedMenu = menu.settings
                end
            end),
        start = button.new(windowWidth / 2 - 60, windowHeight / 4, menu.sprites.base, "Play", function(self) GameStates.play = true self.hide = true menu.main.player2.hide = true end),
        player2 = button.new(windowWidth / 2 - 60, windowHeight / 4 + 100,menu.sprites.base, "2 Player", player2)
    }
    menu.settings = {
        exit = button.new(windowWidth / 2 - menu.sprites.base:getWidth() / 2, windowHeight / 2, menu.sprites.base, "Exit", love.event.quit),
        toggleFullscreen = button.new(windowWidth / 2 - menu.sprites.base:getHeight(), windowHeight / 2 - 94, menu.sprites.base, "Toggle Fullscreen", function()love.window.setFullscreen(not love.window.getFullscreen()) adjustButtons() end)
    }
    
    menu.main.settings.hide = true

    menu.selectedMenu = menu.main
    menu.selectedButton = nil
end

function menu.update(dt)
    for _, b in pairs(menu.selectedMenu) do
        if menu.main.settings:checkPressed() and not b.hide then
            menu.selectedButton = menu.main.settings
        elseif b:checkPressed() and not b.hide then
            menu.selectedButton = b
        end
    end
end

function menu.mousepressed(x, y, mButton)
    if menu.selectedButton and mButton == 1 and menu.selectedButton:checkPressed() then
        menu.selectedButton.func(menu.selectedButton)
    end
end

function menu.keypressed(key)
    if key == "escape" then
        menu.main.settings:activate()
    end
end

function menu.draw()
    menu.main.settings:draw()
    for _, b in pairs(menu.selectedMenu) do
        b:draw()
    end
end

return menu