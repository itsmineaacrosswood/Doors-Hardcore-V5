-- Frosbite (V5)
local hints = {
    "You seem to have freeze'd out...",
    "Maybe something that can keep you warm?"
}

local HEIGHT_OFFSET = 8.5

local rep = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local G = getgenv()

G.LoadGithubModel = function(url)
    if not (writefile and getcustomasset and request) then return nil end
    
    local function generateFileName(u)
        local hash = 0
        for i = 1, #u do
            hash = (hash * 31 + string.byte(u, i)) % 2^32
        end
        return "frost_" .. tostring(hash) .. ".rbxm"
    end
    
    local fileName = generateFileName(url)
    local success, exists = pcall(function()
        return isfile and isfile(fileName)
    end)
    
    if success and exists then
        local assetId = getcustomasset(fileName)
        local loadSuccess, result = pcall(function()
            return game:GetObjects(assetId)[1]
        end)
        if loadSuccess and result then return result end
    end
    
    local response = request({Url = url, Method = "GET"})
    if not response or response.StatusCode ~= 200 then return nil end
    
    writefile(fileName, response.Body)
    local assetId = getcustomasset(fileName)
    local loadSuccess, result = pcall(function()
        return game:GetObjects(assetId)[1]
    end)
    
    if loadSuccess and result then return result end
    return nil
end

local frostURL = "https://raw.githubusercontent.com/Francisco1692qzd/Doors-Hotel-Hardcore/main/newFrostbite.rbxm"

task.spawn(function()
    local camera = workspace.CurrentCamera
    local camShake = nil
    local shakeOk, cameraShaker = pcall(function()
        return require(rep:WaitForChild("CameraShaker"))
    end)
    
    if shakeOk and cameraShaker then
        camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
            camera.CFrame = camera.CFrame * cf
        end)
        camShake:Start()
    end
    
    local gameData = rep:WaitForChild("GameData")
    local latestRoom = gameData:WaitForChild("LatestRoom")
    local room = workspace.CurrentRooms:FindFirstChild(tostring(latestRoom.Value))
    if not room then return end
    
    local player = Players.LocalPlayer
    local entity = G.LoadGithubModel and G.LoadGithubModel(frostURL)
    if not entity then return end

    for _, obj in ipairs(entity:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Anchored = true
            obj.CanCollide = false
        end
    end

    entity.Parent = workspace

    local part = entity:FindFirstChild("Part") or entity:FindFirstChildWhichIsA("BasePart")
    if not part then
        entity:Destroy()
        return
    end

    local spawnCFrame
    local nodes = room:FindFirstChild("Nodes")
    local childrenNodes = nodes and nodes:GetChildren() or {}

    if #childrenNodes > 0 then
        local randomNode = childrenNodes[math.random(1, #childrenNodes)]
        spawnCFrame = randomNode.CFrame * CFrame.new(math.random(-4, 4), HEIGHT_OFFSET, math.random(-4, 4))
    else
        local roomCF, roomSize = room:GetBoundingBox()
        local floorY = room:FindFirstChild("RoomStart") and room.RoomStart.Position.Y or (roomCF.Position.Y - roomSize.Y / 2)
        spawnCFrame = CFrame.new(roomCF.Position.X, floorY + HEIGHT_OFFSET, roomCF.Position.Z)
    end

    if entity:IsA("Model") then
        entity:PivotTo(spawnCFrame)
    else
        part.CFrame = spawnCFrame
    end

    local static = part:FindFirstChild("Static Effect")
    if static and static:IsA("Sound") then
        static:Play()
    end

    local shaking = true
    local active = false
    local turn1 = true

    task.spawn(function()
        while entity and entity.Parent and turn1 do
            task.wait(0.5)
            if shaking and camShake then
                camShake:ShakeOnce(14, 30, 0, 4)
            end
        end
    end)

    task.wait(5.33)
    shaking = false
    turn1 = false
    if static and static:IsA("Sound") then
        TweenService:Create(static, TweenInfo.new(1.4), {PlaybackSpeed = 0}):Play()
    end
    task.wait(2.8)

    active = true

    task.spawn(function()
        while entity and entity.Parent and active do
            task.wait(0.5)
            if not shaking and camShake then
                camShake:ShakeOnce(20, 30, 0, 3)
            end
        end
    end)

    local ambience = part:FindFirstChild("Ambience")
    local ambienceFar = part:FindFirstChild("AmbienceFar")
    if ambience then ambience:Play() end
    if ambienceFar then ambienceFar:Play() end

    local attachment = part:FindFirstChild("Attachment")
    if attachment then
        local heylois = attachment:FindFirstChild("Heylois")
        local face = attachment:FindFirstChild("face")
        if heylois then heylois.Enabled = true end
        if face then face.Enabled = true end
    end

    task.delay(1.3, function()
        task.spawn(function()
            while active and entity and entity.Parent do
                local char = player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if char and hum and hum.Health > 0 then
                    local hasHeat = false
                    local tool = char:FindFirstChild("Lighter") or char:FindFirstChild("Candle")
                    
                    if tool then
                        for _, obj in ipairs(tool:GetDescendants()) do
                            if obj:IsA("PointLight") and obj.Enabled then
                                hasHeat = true
                                break
                            end
                        end
                    end

                    if not hasHeat then
                        hum:TakeDamage(10)
                        if hum.Health <= 0 then
                            pcall(function()
                                rep.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Frostbite"
                                if rep:FindFirstChild("RemotesFolder") then
                                    firesignal(rep.RemotesFolder.DeathHint.OnClientEvent, hints, "Blue")
                                elseif rep:FindFirstChild("Bricks") then
                                    firesignal(rep.Bricks.DeathHint.OnClientEvent, hints)
                                end
                            end)
                            break
                        end
                    end
                end
                task.wait(1)
            end
        end)
    end)

    latestRoom.Changed:Wait()
    
    shaking = true
    active = false
    if ambience then ambience:Stop() end
    if ambienceFar then ambienceFar:Stop() end
    if attachment then
        local heylois = attachment:FindFirstChild("Heylois")
        local face = attachment:FindFirstChild("face")
        if heylois then heylois.Enabled = false end
        if face then face.Enabled = false end
    end
    
    task.wait(2.6)
    if entity then entity:Destroy() end
end)
