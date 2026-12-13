local sone = require("libs.sone")
local audio = {}

audio.data = {}

function audio.load()
    audio.data.fireball = love.sound.newSoundData("audio/sounds/fireball.mp3")
    audio.bank = {}
    audio.data.punch = love.sound.newSoundData("audio/sounds/punch.mp3")
    audio.data.hit = love.sound.newSoundData("audio/sounds/hit.mp3")

    sone.fadeOut(audio.data.fireball, 1, "outSine")
end

return audio