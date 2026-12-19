-- Cease (V5)
local G = getgenv()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

G.LoadGithubModel = function(url)
    if not (writefile and getcustomasset and request) then return nil end

    local function generateFileName(u)
        local hash = 0
        for i = 1, #u do
            hash = (hash * 31 + string.byte(u, i)) % 2^32
        end
        return "cease_" .. tostring(hash) .. ".rbxm"
    end

    local fileName = generateFileName(url)
    local success, exists = pcall(function() return isfile and isfile(fileName) end)

    if success and exists then
        local assetId = getcustomasset(fileName)
        local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
        if loadSuccess and result then return result end
    end

    local response = request({Url = url, Method = "GET"})
    if not response or response.StatusCode ~= 200 then return nil end

    writefile(fileName, response.Body)
    local assetId = getcustomasset(fileName)
    local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
    if loadSuccess and result then return result end
    return nil
end

local function ceasetheroom()
    local flySpeed = 45
    local heightOffset = Vector3.new(0, 3.8, 0)
    local gameData = ReplicatedStorage:WaitForChild("GameData")
    local latestRoom = gameData:WaitForChild("LatestRoom")
    local currentRooms = workspace:WaitForChild("CurrentRooms")
    local player = Players.LocalPlayer

    if latestRoom.Value == 50 or latestRoom.Value == 100 then return end
    for _, sound in ipairs(ReplicatedStorage:GetDescendants()) do
        if sound:IsA("Sound") and sound.IsPlaying and (sound.Name:find("Music") or sound.Name == "Shade") then
            return
        end
    end

    local rawUrl = "https://raw.githubusercontent.com/Francisco1692qzd/Doors-Hotel-Hardcore/main/Cease.rbxm"
    local entity = G.LoadGithubModel and G.LoadGithubModel(rawUrl)
    if not entity then return end

    for _, obj in ipairs(entity:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Anchored = true
            obj.CanCollide = false
        elseif obj:IsA("BodyMover") then
            obj:Destroy()
        end
    end

    entity.Parent = workspace
    local entityPart = entity:FindFirstChild("Cease") or entity:FindFirstChildWhichIsA("BasePart")
    if not entityPart then entity:Destroy() return end

    local camShake, cameraShaker
    local okShake, mod = pcall(function() return require(ReplicatedStorage:WaitForChild("CameraShaker")) end)
    if okShake and mod then
        cameraShaker = mod
        local camera = workspace.CurrentCamera
        camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf) camera.CFrame = camera.CFrame * cf end)
        camShake:Start()
        camShake:Shake(cameraShaker.Presets.Earthquake)
    end

    local silenceSound = entity:FindFirstChild("Silence", true)
    local rushSound = entity:FindFirstChild("Rush", true)
    local startAmbience = entity:FindFirstChild("Ambeince_Cease_Start", true)
    if silenceSound and silenceSound:IsA("Sound") then silenceSound:Play() end
    if startAmbience and startAmbience:IsA("Sound") then startAmbience:Play() end

    local tweenLights = TweenInfo.new(1)
    local blueColor = {Color = Color3.fromRGB(0, 0, 255)}
    local darkBlueColor = {Color = Color3.fromRGB(0, 0, 155)}

    for _, v in ipairs(currentRooms:GetDescendants()) do
        if v:IsA("Light") then
            TweenService:Create(v, tweenLights, blueColor):Play()
            if v.Parent and v.Parent.Name == "LightFixture" and v.Parent:IsA("BasePart") then
                TweenService:Create(v.Parent, tweenLights, blueColor):Play()
            end
        end
    end

    task.delay(3, function()
        for _, v in ipairs(currentRooms:GetDescendants()) do
            if v:IsA("Light") then
                TweenService:Create(v, tweenLights, darkBlueColor):Play()
                if v.Parent and v.Parent.Name == "LightFixture" and v.Parent:IsA("BasePart") then
                    TweenService:Create(v.Parent, tweenLights, darkBlueColor):Play()
                end
            end
        end
    end)

    task.wait(2)
    if rushSound and rushSound:IsA("Sound") then rushSound:Play() end

    local waypoints, roomNumbers = {}, {}
    for _, r in ipairs(currentRooms:GetChildren()) do
        local num = tonumber(r.Name)
        if num and num <= latestRoom.Value + 1 then
            table.insert(roomNumbers, num)
        end
    end
    table.sort(roomNumbers)

    for _, num in ipairs(roomNumbers) do
        local room = currentRooms:FindFirstChild(tostring(num))
        if room then
            local nodes = room:FindFirstChild("Nodes")
            local nodeChildren = nodes and nodes:GetChildren() or {}
            if #nodeChildren > 0 then
                for v = 1, #nodeChildren do
                    local n = nodes:FindFirstChild(tostring(v))
                    if n then table.insert(waypoints, n.CFrame + heightOffset) end
                end
            else
                local entrance = room:FindFirstChild("RoomEntrance")
                local exit = room:FindFirstChild("RoomExit")
                if entrance then table.insert(waypoints, entrance.CFrame + heightOffset) end
                if exit then table.insert(waypoints, exit.CFrame + heightOffset) end
                if not entrance and not exit then
                    table.insert(waypoints, room:GetBoundingBox() + heightOffset)
                end
            end
        end
    end

    if #waypoints > 0 then
        if entity:IsA("Model") then entity:PivotTo(waypoints[1]) else entityPart.CFrame = waypoints[1] end
    end

    local killed, active = false, true
    local function canSeeTarget(target, range)
        if killed then return false end
        local hrp = target:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        local origin = entityPart.Position
        local diff = hrp.Position - origin
        if diff.Magnitude > range then return false end
        local rayParams = RaycastParams.new()
        rayParams.FilterDescendantsInstances = {entity}
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local result = workspace:Raycast(origin, diff.Unit * range, rayParams)
        if result and result.Instance and result.Instance:IsDescendantOf(target) then
            killed = true
            return true
        end
        return false
    end

    task.spawn(function()
        while active and entity and entity.Parent do
            task.wait(0.05)
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if char and hum and hrp and hum.Health > 0 then
                if canSeeTarget(char, 60) and hum.MoveDirection.Magnitude > 0 then
                    hum:TakeDamage(100)
                    pcall(function()
                        ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Cease"
                        local hints = {
                            "You died to Cease...",
                            "Maybe trying to not move when he's nearby?"
                        }
                        local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
                        if rem then firesignal(rem.DeathHint.OnClientEvent, hints, "Blue") end
                    end)
                end
                if (entityPart.Position - hrp.Position).Magnitude <= 60 and camShake then
                    camShake:ShakeOnce(2.4, 25, 0.5, 2)
                end
            end
        end
    end)

    for idx = 2, #waypoints do
        if not entity or not entity.Parent then break end
        local targetPos = waypoints[idx].Position
        local startPos = entity:GetPivot().Position
        local duration = math.max((targetPos - startPos).Magnitude / flySpeed, 0.05)
        local elapsed = 0

        while elapsed < duration and entity and entity.Parent do
            elapsed += RunService.Heartbeat:Wait()
            local alpha = math.clamp(elapsed / duration, 0, 1)
            local currentPos = startPos:Lerp(targetPos, alpha)
            local lookCF = CFrame.lookAt(currentPos, targetPos + Vector3.new(0, 0.001, 0))
            local finalCF = CFrame.new(currentPos) * lookCF.Rotation
            if entity:IsA("Model") then entity:PivotTo(finalCF) else entityPart.CFrame = finalCF end
        end
    end

    active = false
    if rushSound and rushSound:IsA("Sound") then rushSound:Stop() end
    if silenceSound and silenceSound:IsA("Sound") then silenceSound:Stop() end
    entityPart.Anchored = false
    game:GetService("Debris"):AddItem(entity, 3)
end

task.spawn(function() pcall(ceasetheroom) end)
