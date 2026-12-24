local player = require("src/player")
local enemyFile = require("src.enemy")
local audio = require("src.audio")

local game = {}

ShowCollisionBoxes = false

---@class Camera
---@field x number
---@field y number
---@field speed number
---@field zoom number
---@field sx number
---@field sy number
Camera = {}

local fireballPositions = {}
local FIREBALL_LIGHT_RADIUS = 50

---@enum CameraModes
CameraModes = {
    FIXED = 0,
    FOLLOW = 1
}

---@type love.Image
local background

local healthbar

local round = 1
local playerWins = 0
local enemyWins = 0
local roundTextShowTime = 3

local winningPlayer = ""

RoundFinished = true

function game.load()
    audio.load()
    Camera.x = 0
    Camera.y = 0
    Camera.speed = 8
    Camera.zoom = 1.1

    ---@type Ranged[]
    Fireballs = {}
    FireballShader = love.graphics.newShader("shaders/fireball.glsl")
    FireballShader:send("num_lights", 2)
    FireballShader:send("light_colour", {1, 1, 1})

    PlayerFlashShader = love.graphics.newShader("shaders/player_flash.glsl")

    background = love.graphics.newImage("sprites/background.png")
    healthbar = love.graphics.newImage("sprites/healthbar.png")

    --[[ParticleSystem = love.graphics.newParticleSystem(love.graphics.newImage("sprites/fireparticle.png"))
    ParticleSystem:setEmitterLifetime(-1)
    ParticleSystem:setEmissionRate(3)
    ParticleSystem:setParticleLifetime(5, 5)
    ParticleSystem:setLinearAcceleration(0, 50, 0, 300)
    ParticleSystem:setBufferSize(100)
    ParticleSystem:setSpread(math.rad(90))
    ParticleSystem:setTangentialAcceleration(-20, 20)
    ParticleSystem:setSpin(0, 5)]]
end

---@return number, number
local function getScale()
    local sx = Camera.zoom * love.graphics.getWidth() / GameWidth
    local sy = Camera.zoom * love.graphics.getHeight() / GameHeight

    return sx, sy
end

---@param amplitude number
function Camera:shake(amplitude)
    self.x = self.x + Rng:random(1, amplitude)
    self.y = self.y + Rng:random(1, amplitude)
end

---@param mode CameraModes
function Camera:attach(x, y, mode, dt)
    if mode == CameraModes.FIXED then
        self.x = x
        self.y = y
    elseif mode == CameraModes.FOLLOW then
        local dx = x - self.x
        local dy = y - self.y

        self.x = self.x + dx * self.speed * dt
        self.y = self.y + dy * self.speed * dt
    end
end

---@param x number
---@return number
function Camera:screenX(x)
    local sx = getScale()

    return (x + self.x) / sx
end

---@param y number
---@return number
function Camera:screenY(y)
    local _, sy = getScale()
    return (y + self.y) / sy
end

function Camera:zoomLerp(x, dt)
    local dx = x - self.zoom
    self.zoom = self.zoom + dx * dt
end

function Camera:worldX(x)
    local sx = getScale()
    return (x - self.x) * sx
end

function Camera:worldY(y)
    local _, sy = getScale()
    return (y - self.y) * sy
end

---@param minX number
---@param maxX number
---@param minY number
---@param maxY number
function Camera:clamp(minX, maxX, minY, maxY)
    self.x = math.max(minX, math.min(maxX, self.x))
    self.y = math.max(minY, math.min(maxY, self.y))
end

local function updateRound()
    if playerWins == 2 then
        winningPlayer = "Player"
        return
    
    elseif enemyWins == 2 then
        winningPlayer = "Enemy"
        return
    end

    if player.player.health <= 0 then
        enemyWins = enemyWins + 1
        RoundFinished = true

    elseif enemy.health <= 0 then
        playerWins = playerWins + 1
        RoundFinished = true
        
    end
end

local function startRound()
    enemyFile.startRound()
    player.startRound()
    round = round + 1
end

local winningPlayerTime = 4

function game.update(dt)
    if RoundFinished and playerWins < 2 and enemyWins < 2 then
        roundTextShowTime = roundTextShowTime - dt
        if roundTextShowTime <= 0 then
            RoundFinished = false
            roundTextShowTime = 3
            startRound()
        end

        return
    end

    if winningPlayer ~= "" then
        winningPlayerTime = winningPlayerTime - dt
    end

    --[[ParticleSystem:setPosition(love.mouse.getPosition())
    ParticleSystem:update(dt)

    if love.keyboard.isDown("e") then
        ParticleSystem:emit(2)
    end]]

    if player.player.dashing then
        Camera:zoomLerp(0.9, dt)
    else
        Camera:zoomLerp(1.1, dt)
    end

    for i, r in ipairs(Fireballs) do
        r.lifeTime = r.lifeTime - dt
        r.body:setLinearVelocity(r.speed, 0)
        r.anim:update(dt)

        fireballPositions[i] = {Camera:worldX(r.body:getX()), Camera:worldY(r.body:getY()), FIREBALL_LIGHT_RADIUS * getScale()}
        if r.lifeTime <= 0 then
            r:destroy()
            table.remove(Fireballs, i)
            table.remove(fireballPositions, i)
            break
        end
    end

    if #fireballPositions > 0 then
        FireballShader:send("num_lights", #fireballPositions)
        FireballShader:send("light_positions", unpack(fireballPositions))
    end

    Camera:clamp(0, 0, 0, 0)
    player.update(dt)
    enemyFile.update(dt)

    updateRound()
    if winningPlayerTime <= 0 then
        love.event.quit()
    end
end

local function drawFireballs()
    for _, fb in ipairs(Fireballs) do
        if ShowCollisionBoxes then
            fb:drawCollisionBoxes()
        end
        fb:draw()
    end
end

---@param plr Player
local function drawHealthBar(plr, x, y, mode)
    local healthPercent = plr.health / plr.maxHealth
    local scale = 256
    love.graphics.draw(healthbar, x, y, 0, 2, 1)
    love.graphics.setColor(1 - healthPercent, healthPercent, 0)
    if mode == "left" then
        love.graphics.rectangle("fill", x + 2, y + 1, healthPercent * scale, 28)
    
    elseif mode == "right" then
        love.graphics.rectangle("fill", x + scale, y + 1, -healthPercent * scale, 28)
    end
    love.graphics.setColor(1, 1, 1)
end

function game.draw()
    love.graphics.push()
    local sx, sy = getScale()
    love.graphics.translate(-Camera.x * sx, -Camera.y * sy)
    love.graphics.scale(sx, sy)
    love.graphics.setShader(FireballShader)
    love.graphics.draw(background, 0, 0, 0, GameWidth / background:getWidth(), GameHeight / background:getHeight())
    
    if ShowCollisionBoxes then
        love.graphics.polygon("line", Floor.body:getWorldPoints(Floor.shape:getPoints()))
        love.graphics.polygon("line", LeftWall.body:getWorldPoints(LeftWall.shape:getPoints()))
        love.graphics.polygon("line", RightWall.body:getWorldPoints(RightWall.shape:getPoints()))
        enemy:drawCollisionBoxes()
        player.player:drawCollisionBoxes()
    end
    
    player.draw()
    enemyFile.draw()
    drawFireballs()
    love.graphics.pop()
    --love.graphics.draw(ParticleSystem)

    drawHealthBar(player.player, 10, 25, "left")
    drawHealthBar(enemy, love.graphics.getWidth() - 266, 25, "right")

    if winningPlayer ~= "" then
        love.graphics.print(string.format("%s wins!", winningPlayer), love.graphics.getWidth() / 2, love.graphics.getHeight() / 2)
    end

    if RoundFinished then
        love.graphics.print(string.format("Round %d", round), love.graphics.getWidth() / 2 - 3, love.graphics.getHeight() / 2 - 50)
    end

    if roundTextShowTime <= 0.5 then
        love.graphics.print("Fight!", love.graphics.getWidth() / 2, love.graphics.getHeight() /2 - 20)
    end
end

return game