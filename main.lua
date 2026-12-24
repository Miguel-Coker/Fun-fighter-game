local player = require("src/player")
local enemyFile = require("src.enemy")
local menu = require("src.menu")
local game = require("src.game")

World = love.physics.newWorld(0, 1000)

GameWidth = 1920
GameHeight = 1080

---@enum Collision_categories
Categories = {
    PLAYER_HURT_BOX = 1,
    PLAYER_HIT_BOX = 2,
    FLOOR = 4,
    NONE = 16
}

local attackCooldown = 0

local function beginContact(bodyA, bodyB)
    local userA = bodyA:getUserData()
    local userB = bodyB:getUserData()

    if userA == "player_hurtbox" and userB == "floor" or userA == "floor" and userB == "player_hurtbox" then
        player.player.canJump = true
    end

    if (userA == "enemy_hurtbox" and userB == "floor" or userA == "floor" and userB == "enemy_hurtbox") then
        enemy.canJump = true
    end

    if attackCooldown > 0 then
        return
    end

    if (userA == "player_fireball" and userB == "enemy_hurtbox" or userB == "player_fireball" and userA == "enemy_hurtbox") then
        enemy.health = enemy.health - player.player.rangedAttack.damage
        attackCooldown = 0.2
    end

    if (userA == "player_hurtbox" and userB == "enemy_fireball" or userA == "enemy_fireball" and userB == "player_hurtbox") then
        player.player.health = player.player.health - enemy.rangedAttack.damage
        attackCooldown = 0.2
    end

    if (userA == "player_hitbox" and userB == "enemy_hurtbox" or userA == "enemy_hurtbox" and userB == "player_hitbox") then
        enemy:takeDamage(player.player.attack.damage)

        attackCooldown = 0.2
    end

    if (userA == "enemy_hitbox" and userB == "player_hurtbox" or userA == "player_hurtbox" and userB == "enemy_hitbox") then
        player.player:takeDamage(enemy.attack.damage)
        attackCooldown = 0.2
    end
end

local function endContact(bodyA, bodyB)
    local userA = bodyA:getUserData()
    local userB = bodyB:getUserData()

    if userA == "player_hurtbox" and userB == "enemy_hitbox" or userB == "player_hurtbox" and userA == "enemy_hitbox" then
        player.player.colour = {0.6, 0.6, 1}
    end

    if userA == "player_hurtbox" and userB == "floor" or userA == "floor" and userB == "player_hurtbox" then
        player.player.canJump = false
    end

    if (userA == "enemy_hurtbox" and userB == "floor" or userA == "floor" and userB == "enemy_hurtbox") then
        enemy.canJump = false
    end
end

GameStates = {
    play = false,
    pause = false,
    settings = false,
    player2 = false,
    multiplayer = false
}

---@diagnostic disable-next-line: duplicate-set-field
function love.load()
    print(love.getVersion())
    love.window.setFullscreen(true)
    love.graphics.setDefaultFilter("nearest", "nearest")

    Rng = love.math.newRandomGenerator()

    World:setCallbacks(beginContact, endContact)

    ---@type Joystick[]?
    Joysticks = nil
    JoystickMaps = {
        nintendo = {
            jump = "b",
            punch = "y",
            spinKick = "x",
            kick = "a"
        },
        xbox = {
            jump = "a",
            punch = "x", 
            spinKick = "y",
            kick = "b"
        }
    }

    game.load()

    Floor = {}
    Floor.body = love.physics.newBody(World, 1000, GameHeight / 1.5, "static")
    Floor.shape = love.physics.newRectangleShape(2000, 100)
    Floor.fixture = love.physics.newFixture(Floor.body, Floor.shape)
    Floor.fixture:setUserData("floor")
    Floor.fixture:setCategory(Categories.FLOOR)

    LeftWall = {}
    LeftWall.body = love.physics.newBody(World, 0, 400, "static")
    LeftWall.shape = love.physics.newRectangleShape(50, 600)
    LeftWall.fixture = love.physics.newFixture(LeftWall.body, LeftWall.shape)
    LeftWall.fixture:setUserData("left_wall")
    LeftWall.fixture:setCategory(Categories.FLOOR)

    RightWall = {}
    RightWall.body = love.physics.newBody(World, GameWidth, 400, "static")
    RightWall.shape = love.physics.newRectangleShape(50, 600)
    RightWall.fixture = love.physics.newFixture(RightWall.body, RightWall.shape)
    RightWall.fixture:setUserData("right_wall")
    RightWall.fixture:setCategory(Categories.FLOOR)

    menu.load()
    player.load()
    enemyFile.load(player.player)
end

---@diagnostic disable-next-line: duplicate-set-field
function love.keypressed(key)
    menu.keypressed(key)

    if key == "f11" then
        menu.settings.toggleFullscreen:activate()
    end

    if key == "p" then
        GameStates.pause = not GameStates.pause
    end

    if RoundFinished then
        return
    end

    if key == "h" then
        ShowCollisionBoxes = not ShowCollisionBoxes
    end 

    player.keypressed(key)

    if GameStates.player2 then
        return
    end

    if key == "i" and player.player.anim == player.player.anims.castfireball then
        enemy:dash()
        enemy:jump()
    end
end

---@diagnostic disable-next-line: duplicate-set-field
function love.keyreleased(key)
    player.keyreleased(key)
end

---@diagnostic disable-next-line: duplicate-set-field
function love.mousepressed(x, y, button)
    menu.mousepressed(x, y, button)
end

---@diagnostic disable-next-line: duplicate-set-field
function love.gamepadpressed(joystick, button)
    if GameStates.player2 == false then
        return
    end
    enemyFile.gamepadpressed(joystick, button)
end

function love.gamepadaxis(joystick, axis, value)
    if GameStates.player2 == false or GameStates.pause then
        return
    end
	enemyFile.gamepadaxis(joystick, axis, value)
end

---@diagnostic disable-next-line: duplicate-set-field
function love.update(dt)
    attackCooldown = attackCooldown - dt
    menu.update(dt)

    if GameStates.play and not GameStates.pause then
        game.update(dt)
        World:update(dt)

    elseif GameStates.settings and Joysticks then
        if Joysticks[1].base:isGamepadDown("dpright") then
            love.mouse.setX(love.mouse.getX() + 200 * dt)
        elseif Joysticks[1].base:isGamepadDown("dpleft") then
            love.mouse.setX(love.mouse.getX() - 200 * dt)
        end
        if Joysticks[1].base:isGamepadDown("dpup") then
            love.mouse.setY(love.mouse.getY() - 200 * dt)
        elseif Joysticks[1].base:isGamepadDown("dpdown") then
            love.mouse.setY(love.mouse.getY() + 200 * dt)
        end
    end
end

---@diagnostic disable-next-line: duplicate-set-field
function love.draw()
    if GameStates.play then
        game.draw()
        if GameStates.pause then
            love.graphics.setColor(0, 1, 0)
            love.graphics.print("PAUSED", love.graphics.getWidth() / 2 - 20, love.graphics.getHeight() / 2 - 80)
            love.graphics.setColor(1, 1, 1)
        end
    end
    menu.draw()
end