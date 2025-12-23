local player = {
    x = 80,
    y = 0,
    width = 1,
    height = 1,
    velocityY = 0,
    isJumping = false
}

local ground = { y = 0, height = 40 }
local obstacles = {}
local spawnTimer = 0
local spawnInterval = 1.5
local gameSpeed = 300
local score = 0
local highScore = 0
local gameOver = false
local gravity = 1400
local jumpForce = -500

local dinoScale = 1

local dino = love.graphics.newImage("assets/dino.png")
local all_obstacles = {
    indexes = {"single", "double", "triple"},
    single = {
        image = love.graphics.newImage("assets/single.png"),
        width = 23.9,
        height = 45
    },
    double = {
        image = love.graphics.newImage("assets/double.png"),
        width = 49.5,
        height = 50.5
    },
    triple = {
        image = love.graphics.newImage("assets/triple.png"),
        width = 76.5,
        height = 52.5,
    }
}

function love.load()
    love.window.setTitle("Haxmas day 10 :3")

    local targetHeight = 60
    dinoScale = targetHeight / dino:getHeight()
    player.width = dino:getWidth() * dinoScale
    player.height = targetHeight

    ground.y = love.graphics.getHeight() - ground.height
    player.y = ground.y - player.height + 1

    love.graphics.setFont(love.graphics.newFont(20))
end

function love.update(dt)
    if gameOver then return end

    score = score + dt * 10
    gameSpeed = 300 + score * 0.5

    if player.isJumping then
        player.velocityY = player.velocityY + gravity * dt
        player.y = player.y + player.velocityY * dt

        if player.y >= ground.y - player.height then
            player.y = ground.y - player.height + 1
            player.isJumping = false
            player.velocityY = 0
        end
    end

    spawnTimer = spawnTimer + dt
    if spawnTimer >= spawnInterval then
        spawnTimer = 0
        spawnInterval = math.random(10, 20) / 10
        spawnObstacle()
    end

    for i = #obstacles, 1, -1 do
        local obs = obstacles[i]
        obs.x = obs.x - gameSpeed * dt

        if obs.x + obs.width < 0 then
            table.remove(obstacles, i)
        end

        if checkCollision(player, obs) then
            gameOver = true
            if score > highScore then
                highScore = score
            end
        end
    end
end

function love.draw()
    love.graphics.clear(1, 1, 1)

    love.graphics.setColor(0, 0, 0)
    love.graphics.line(0, ground.y, love.graphics.getWidth(), ground.y)

    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(dino, player.x, player.y, 0, dinoScale, dinoScale)

    for _, obs in pairs(obstacles) do
        love.graphics.draw(obs.image, obs.x, obs.y, 0,
            obs.width / obs.image:getWidth(),
            obs.height / obs.image:getHeight())
    end

    love.graphics.setColor(0, 0, 0)
    love.graphics.print("Score: " .. math.floor(score), 10, 10)
    love.graphics.print("High Score: " .. math.floor(highScore), 10, 35)

    if gameOver then
        love.graphics.setColor(0, 0, 0, 0.7)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())

        love.graphics.setColor(1, 1, 1)
        love.graphics.print("GAME OVER", love.graphics.getWidth() / 2 - 60, love.graphics.getHeight() / 2 - 30)
        love.graphics.print("Press SPACE to restart", love.graphics.getWidth() / 2 - 100, love.graphics.getHeight() / 2 + 10)
    end
end

function love.keypressed(key)
    if key == "space" or key == "up" then
        if gameOver then
            restartGame()
        elseif not player.isJumping then
            player.isJumping = true
            player.velocityY = jumpForce
        end
    end

    if key == "escape" then
        love.event.quit()
    end
end

function spawnObstacle()
    local index = all_obstacles.indexes[math.random(#all_obstacles.indexes)]
    local obstacle = all_obstacles[index]
    obstacle.x = love.graphics.getWidth()
    obstacle.y = ground.y - obstacle.height + 1
    table.insert(obstacles, obstacle)
end

function checkCollision(a, b)
    -- Makes hitboxes slightly smaller so the game feels better :3
    return a.x < (b.x + b.width) * 0.93 and
           a.x + a.width > b.x * 1.07 and
           a.y < (b.y + b.height) * 0.93 and
           a.y + a.height > b.y * 1.07
end

function restartGame()
    gameOver = false
    score = 0
    obstacles = {}
    spawnTimer = 0
    gameSpeed = 300
    player.y = ground.y - player.height + 1
    player.isJumping = false
    player.velocityY = 0
end
