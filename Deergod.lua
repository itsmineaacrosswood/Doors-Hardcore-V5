-- Deer god (V5)
local G = getgenv()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

G.LoadGithubAudio = function(url)
    if not (writefile and request) then return nil end
    local hasGetCustomAsset = (type(getcustomasset) == "function")
    local hasGetCustomAssetAsync = (type(getcustomassetasync) == "function")
    local hasGetAsset = (type(getasset) == "function")

    local function pathToAssetId(path)
        if hasGetCustomAsset then
            local ok, assetId = pcall(getcustomasset, path)
            if ok and type(assetId) == "string" and #assetId > 0 then return assetId end
            hasGetCustomAsset = false
        end
        if hasGetCustomAssetAsync then
            local ok, assetId = pcall(getcustomassetasync, path)
            if ok and type(assetId) == "string" and #assetId > 0 then return assetId end
            hasGetCustomAssetAsync = false
        end
        if hasGetAsset then
            local ok, assetId = pcall(getasset, path)
            if ok and type(assetId) == "string" and #assetId > 0 then return assetId end
            hasGetAsset = false
        end
        return "rbxasset://" .. path
    end

    local okReq, response = pcall(request, {
        Url = url .. "?t=" .. math.random(1, 100000),
        Method = "GET",
        Headers = { ["Accept"] = "audio/mpeg, audio/ogg, application/octet-stream" }
    })
    if not okReq or not response or response.StatusCode ~= 200 then return nil end

    local fileName = "deergodchase_" .. tostring(math.floor(tick())) .. ".mp3"
    if not pcall(writefile, fileName, response.Body) then return nil end
    return pathToAssetId(fileName)
end

local function DeerGod()
    local flySpeed = 18
    local heightOffset = Vector3.new(0, 4.5, 0)
    local gameData = ReplicatedStorage:WaitForChild("GameData")
    local latestRoom = gameData:WaitForChild("LatestRoom")
    local currentRooms = workspace:WaitForChild("CurrentRooms")
    local player = Players.LocalPlayer

    local startRoomNumber = latestRoom.Value
    local startRoom = currentRooms:FindFirstChild(tostring(startRoomNumber))

    if latestRoom.Value == 50 or latestRoom.Value == 100 then return end
    for _, sound in ipairs(ReplicatedStorage:GetDescendants()) do
        if sound:IsA("Sound") and sound.IsPlaying and (sound.Name:find("Music") or sound.Name == "Shade") then
            return
        end
    end

    local okObj, objects = pcall(function() return game:GetObjects("rbxassetid://12262883448") end)
    local entity = okObj and objects and objects[1]
    if not entity then return end

    for _, obj in ipairs(entity:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Anchored = true
            obj.CanCollide = false
        end
    end
    entity.Parent = workspace

    local entityPart = entity:FindFirstChildWhichIsA("BasePart")
    if not entityPart then entity:Destroy() return end

    local chaseTheme = G.LoadGithubAudio("https://githubusercontent.com")
    local chaseMusic = Instance.new("Sound", workspace)
    if chaseTheme then chaseMusic.SoundId = chaseTheme end
    chaseMusic.Volume = 3
    chaseMusic.Looped = true
    chaseMusic:Play()

    local camShake, cameraShaker
    local okShake, mod = pcall(function() return require(ReplicatedStorage:WaitForChild("CameraShaker")) end)
    if okShake and mod then
        cameraShaker = mod
        local camera = workspace.CurrentCamera
        camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf) camera.CFrame = camera.CFrame * cf end)
        camShake:Start()
    end

    if startRoom then
        local roomLights, neonParts = {}, {}
        for _, obj in ipairs(startRoom:GetDescendants()) do
            if obj:IsA("Light") then
                table.insert(roomLights, obj)
            elseif obj:IsA("BasePart") and obj.Material == Enum.Material.Neon then
                table.insert(neonParts, obj)
            end
        end

        task.spawn(function()
            local toggle = false
            while startRoom and startRoom.Parent do
                toggle = not toggle
                for _, l in ipairs(roomLights) do
                    if l and l.Parent then
                        l.Enabled = (math.random(1, 3) == 1) and not toggle or toggle
                    end
                end
                for _, p in ipairs(neonParts) do
                    if p and p.Parent then
                        local on = (math.random(1, 3) == 1) and not toggle or toggle
                        p.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
                    end
                end
                task.wait(0.03)
            end
        end)
    end

    local waypoints, roomNumbers = {}, {}
    for _, r in ipairs(currentRooms:GetChildren()) do
        local num = tonumber(r.Name)
        if num and num <= latestRoom.Value + 1 then table.insert(roomNumbers, num) end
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
                if not entrance and not exit then table.insert(waypoints, room:GetBoundingBox() + heightOffset) end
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

    task.wait(1)
    task.spawn(function()
        while active and entity and entity.Parent do
            task.wait(0.05)
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and hum and hum.Health > 0 and canSeeTarget(char, 50) and not char:GetAttribute("Hiding") then
                hum:TakeDamage(100)
                pcall(function()
                    ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Deer God"
                    local hints = {"You died to Dear god...", "Hide wont work, so try running", "Avoid eye contact!"}
                    local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
                    if rem then firesignal(rem.DeathHint.OnClientEvent, hints, "Blue") end
                end)
            end
        end
    end)

    task.spawn(function()
        while active and entity and entity.Parent do
            task.wait(1.6)
            if active and camShake and cameraShaker then camShake:Shake(cameraShaker.Presets.Earthquake) end
        end
    end)

    local startTime = tick()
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
            local hoverY = math.sin((tick() - startTime) * 3.5) * 0.65
            local lookCF = CFrame.lookAt(currentPos, targetPos + Vector3.new(0, 0.001, 0))
            local finalCF = CFrame.new(currentPos + Vector3.new(0, hoverY, 0)) * lookCF.Rotation
            if entity:IsA("Model") then entity:PivotTo(finalCF) else entityPart.CFrame = finalCF end
        end
    end

    active = false
    local sinkStart = entity:GetPivot()
    local sinkTime = 0
    while sinkTime < 1.5 and entity and entity.Parent do
        sinkTime += RunService.Heartbeat:Wait()
        local sinkCF = sinkStart * CFrame.new(0, -80 * math.clamp(sinkTime / 1.5, 0, 1), 0)
        if entity:IsA("Model") then entity:PivotTo(sinkCF) else entityPart.CFrame = sinkCF end
    end

    if entity then entity:Destroy() end
    if chaseMusic then chaseMusic:Destroy() end

    task.wait(2)
    pcall(function()
        local mod = player.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules:FindFirstChild("AchievementUnlock")
        if mod and not workspace:FindFirstChild("DeerGodAchievement") and ReplicatedStorage:FindFirstChild("ModulesShared") then
            require(mod)(nil, "DeerGod")
            local badge = Instance.new("BoolValue", workspace)
            badge.Name = "DeerGodAchievement"
            badge.Value = true
        end
    end)
end

task.spawn(function() pcall(DeerGod) end)
