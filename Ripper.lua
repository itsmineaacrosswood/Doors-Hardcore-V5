-- Ripper (V5)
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
        return "ripper_v2_" .. tostring(hash) .. ".rbxm"
    end

    local fileName = generateFileName(url)
    local success, exists = pcall(function() return isfile and isfile(fileName) end)

    if success and exists then
        local assetId = getcustomasset(fileName)
        local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
        if loadSuccess and result then return result end
    end

    local okReq, response = pcall(request, {Url = url, Method = "GET"})
    if not okReq or not response or response.StatusCode ~= 200 or not response.Body or #response.Body < 100 then
        return nil
    end

    pcall(writefile, fileName, response.Body)
    local assetId = getcustomasset(fileName)
    local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
    if loadSuccess and result then return result end
    return nil
end

G.LoadGithubAudio = function(url)
    if not (writefile and getcustomasset and request) then return nil end

    local function generateFileName(u)
        local hash = 0
        for i = 1, #u do
            hash = (hash * 31 + string.byte(u, i)) % 2^32
        end
        return "ripper_v2_" .. tostring(hash) .. ".mp3"
    end

    local fileName = generateFileName(url)
    local success, exists = pcall(function() return isfile and isfile(fileName) end)

    if success and exists then
        local ok, assetId = pcall(function() return getcustomasset(fileName) end)
        if ok and assetId then return assetId end
    end

    local okReq, response = pcall(request, {
        Url = url .. "?t=" .. math.random(1, 100000),
        Method = "GET",
        Headers = { ["Accept"] = "audio/mpeg, audio/ogg, application/octet-stream" }
    })
    if not okReq or not response or response.StatusCode ~= 200 or not response.Body or #response.Body < 100 then
        return nil
    end

    pcall(writefile, fileName, response.Body)
    local ok, assetId = pcall(function() return getcustomasset(fileName) end)
    if ok then return assetId end
    return nil
end

local function CreateFallbackRipper()
    local model = Instance.new("Model")
    model.Name = "Death"
    local part = Instance.new("Part")
    part.Name = "Ripe"
    part.Size = Vector3.new(6, 6, 6)
    part.Transparency = 1
    part.Anchored = true
    part.CanCollide = false
    part.Parent = model

    local att = Instance.new("Attachment", part)
    att.Name = "ripe"

    local pe = Instance.new("ParticleEmitter", att)
    pe.Texture = "rbxassetid://11971789697"
    pe.Rate = 40
    pe.Lifetime = NumberRange.new(0.4, 0.8)
    pe.Speed = NumberRange.new(2, 6)
    pe.Size = NumberSequence.new(4.5)
    pe.LightEmission = 0.8
    pe.LockedToPart = true

    local light = Instance.new("PointLight", part)
    light.Color = Color3.fromRGB(255, 0, 0)
    light.Range = 25
    light.Brightness = 3

    local sp = Instance.new("Sound", part)
    sp.Name = "Spawn"
    sp.SoundId = "rbxassetid://9125713501"
    sp.Volume = 6

    local amb = Instance.new("Sound", part)
    amb.Name = "Ambush"
    amb.SoundId = "rbxassetid://6963538865"
    amb.Looped = true
    amb.Volume = 10

    return model
end

local function SPAWNHORROR()
    local breakMove = false
    local killed = false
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

    local ambruhspeed = 120
    local ambruhheight = Vector3.new(0, 8, 0)

    local camShake, cameraShaker
    local okShake, mod = pcall(function() return require(ReplicatedStorage:WaitForChild("CameraShaker")) end)
    if okShake and mod then
        cameraShaker = mod
        local camera = workspace.CurrentCamera
        camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
            camera.CFrame = camera.CFrame * cf
        end)
        camShake:Start()
        camShake:Shake(cameraShaker.Presets.Earthquake)
    end

    local domain = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
    local rawURL = "https://" .. domain .. "/Francisco1692qzd/Doors-Hotel-Hardcore/main/ripperfix1.rbxm"
    local gameCrashURL = "https://" .. domain .. "/DripCapybara/Doors-Modes/main/HardcoreMode/game%20crash%20sound.mp3"

    local entity = (G.LoadGithubModel and G.LoadGithubModel(rawURL)) or CreateFallbackRipper()
    if not entity then return end

    for _, obj in ipairs(entity:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Anchored = true
            obj.CanCollide = false
        end
    end
    entity.Parent = workspace

    local tweenLights = TweenInfo.new(1)
    local color = {Color = Color3.fromRGB(255, 0, 0)}
    for _, roomIdx in ipairs({latestRoom.Value, latestRoom.Value - 1}) do
        local r = currentRooms:FindFirstChild(tostring(roomIdx))
        if r then
            for _, v in ipairs(r:GetDescendants()) do
                if v:IsA("Light") then
                    TweenService:Create(v, tweenLights, color):Play()
                    if v.Parent and v.Parent.Name == "LightFixture" and v.Parent:IsA("BasePart") then
                        TweenService:Create(v.Parent, tweenLights, color):Play()
                    end
                end
            end
        end
    end

    local entityPart = entity:FindFirstChild("Ripe") or entity:FindFirstChildWhichIsA("BasePart")
    if not entityPart then entity:Destroy() return end

    local origSpawn = entityPart:FindFirstChild("Spawn")
    if origSpawn and origSpawn:IsA("Sound") then
        local spawnSound = origSpawn:Clone()
        origSpawn:Destroy()
        spawnSound.Parent = workspace
        spawnSound.TimePosition = 0
        spawnSound.Looped = false
        spawnSound:Play()
    end

    local slam = Instance.new("Sound", entityPart)
    slam.Volume = 10
    slam.SoundId = "rbxassetid://1837829565"

    local waypoints, roomNumbers = {}, {}
    for _, r in ipairs(currentRooms:GetChildren()) do
        local num = tonumber(r.Name)
        if num and num <= latestRoom.Value then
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
                for v_idx = 1, #nodeChildren do
                    local node = nodes:FindFirstChild(tostring(v_idx))
                    if node then
                        table.insert(waypoints, {cf = node.CFrame + ambruhheight, room = room})
                    end
                end
            else
                local entrance = room:FindFirstChild("RoomEntrance")
                local exit = room:FindFirstChild("RoomExit")
                if entrance then table.insert(waypoints, {cf = entrance.CFrame + ambruhheight, room = room}) end
                if exit then table.insert(waypoints, {cf = exit.CFrame + ambruhheight, room = room}) end
                if not entrance and not exit then
                    table.insert(waypoints, {cf = room:GetBoundingBox() + ambruhheight, room = room})
                end
            end
        end
    end

    if #waypoints > 0 then
        if entity:IsA("Model") then entity:PivotTo(waypoints[1].cf) else entityPart.CFrame = waypoints[1].cf end
    end

    local function canSeeTarget(target, size)
        if killed then return false end
        local hrp = target:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        local origin = entityPart.Position
        local diff = hrp.Position - origin
        if diff.Magnitude > size then return false end

        local rayParams = RaycastParams.new()
        rayParams.FilterDescendantsInstances = {entity}
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local result = workspace:Raycast(origin, diff.Unit * size, rayParams)
        if result and result.Instance and result.Instance:IsDescendantOf(target) then
            killed = true
            return true
        end
        return false
    end

    task.spawn(function()
        while entityPart and entityPart.Parent and entity and entity.Parent do
            task.wait(0.1)
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if char and hrp then
                if canSeeTarget(char, 50) and not char:GetAttribute("Hiding") then
                    breakMove = true
                    local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
                    gui.Name = "Noise"
                    gui.IgnoreGuiInset = true
                    local img = Instance.new("ImageLabel", gui)
                    img.Size = UDim2.new(1, 0, 1, 0)
                    img.BackgroundTransparency = 1
                    img.Image = "rbxassetid://236542974"
                    img.ImageTransparency = 1

                    task.spawn(function()
                        local clone = entityPart:Clone()
                        clone.Parent = workspace
                        clone.CFrame = entityPart.CFrame
                        for _, x in ipairs(clone:GetDescendants()) do
                            if x:IsA("ParticleEmitter") then
                                task.spawn(function() x.Rate = 9999; task.wait(0.25); x.TimeScale = 0.0 end)
                            elseif x:IsA("Sound") then
                                x.Volume = 0
                            end
                        end
                        entity:Destroy()

                        local crash = Instance.new("Sound", workspace)
                        local crashId = G.LoadGithubAudio(gameCrashURL)
                        if crashId then crash.SoundId = crashId end
                        crash.Volume = 4
                        crash:Play()

                        local static = Instance.new("Sound", workspace)
                        static.SoundId = "rbxassetid://372770465"
                        static.Volume = 10
                        static.Pitch = 0.7

                        local anchor = Instance.new("Part", workspace)
                        anchor.Name = "ripperAnchor"
                        anchor.Anchored = true
                        anchor.CanCollide = false
                        anchor.Transparency = 1
                        anchor.CFrame = workspace.CurrentCamera.CFrame

                        hrp.Anchored = true
                        workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
                        local viewLoop = true
                        task.spawn(function()
                            while viewLoop do
                                workspace.CurrentCamera.CFrame = anchor.CFrame
                                img.Image = "rbxassetid://" .. ({8482795900, 236542974, 184251462, 236777652})[math.random(1, 4)]
                                RunService.RenderStepped:Wait()
                            end
                        end)

                        TweenService:Create(anchor, TweenInfo.new(0.3), {CFrame = CFrame.lookAt(anchor.Position, clone.Position)}):Play()
                        task.wait(1)
                        TweenService:Create(img, TweenInfo.new(2), {ImageTransparency = 0}):Play()
                        static:Play()
                        task.wait(2)
                        viewLoop = false
                        TweenService:Create(img, TweenInfo.new(1), {ImageTransparency = 1}):Play()
                        static:Destroy()
                        hrp.Anchored = false
                        ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Ripper"
                        local hum = char:FindFirstChildWhichIsA("Humanoid")
                        if hum then hum:TakeDamage(100) end
                        local hints = {
                            "You died to who you call Ripper...",
                            "He screams so making you know his presence is here...",
                            "Hide when this happens!"
                        }
                        local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
                        if rem then firesignal(rem.DeathHint.OnClientEvent, hints, "Blue") end
                    end)
                end

                if (entityPart.Position - hrp.Position).Magnitude <= 60 and camShake then
                    camShake:ShakeOnce(15, 25, 0, 2)
                end
            end
            if breakMove then break end
        end
    end)

    local ambushSound = entityPart:FindFirstChild("Ambush")
    if ambushSound and ambushSound:IsA("Sound") then
        ambushSound.SoundId = "rbxassetid://6963538865"
        ambushSound.PlaybackSpeed = 0.37
        ambushSound:Stop()
        ambushSound.Volume = 10
    end

    task.wait(8)

    if ambushSound and ambushSound:IsA("Sound") then
        ambushSound:Play()
        TweenService:Create(ambushSound, TweenInfo.new(6), {Volume = 0.8}):Play()
    end

    for idx = 2, #waypoints do
        if breakMove or not entity or not entity.Parent then break end
        local wp = waypoints[idx]
        local startPos = entity:GetPivot().Position
        local targetPos = wp.cf.Position
        local duration = math.max((targetPos - startPos).Magnitude / ambruhspeed, 0.02)
        local elapsed = 0

        while elapsed < duration and not breakMove and entity and entity.Parent do
            elapsed += RunService.Heartbeat:Wait()
            local alpha = math.clamp(elapsed / duration, 0, 1)
            local currentPos = startPos:Lerp(targetPos, alpha)
            local lookCF = CFrame.lookAt(currentPos, targetPos + Vector3.new(0, 0.001, 0))
            local finalCF = CFrame.new(currentPos) * lookCF.Rotation
            if entity:IsA("Model") then entity:PivotTo(finalCF) else entityPart.CFrame = finalCF end
        end

        if wp.room and wp.room:FindFirstChild("Door") then
            pcall(function() wp.room.Door.ClientOpen:FireServer() end)
        end
    end

    if not breakMove and entity and entity.Parent then
        if camShake and cameraShaker then camShake:Shake(cameraShaker.Presets.Explosion) end
        local lastR = currentRooms:FindFirstChild(tostring(latestRoom.Value))
        if lastR and lastR:FindFirstChild("Door") then
            pcall(function() lastR.Door.ClientOpen:FireServer() end)
        end
        slam:Play()
        task.wait(1)
        entityPart.Anchored = false
        entityPart.CanCollide = false

        pcall(function()
            local mod = player.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules:FindFirstChild("AchievementUnlock")
            if mod and not workspace:FindFirstChild("RipperAchievement") and ReplicatedStorage:FindFirstChild("ModulesShared") then
                require(mod)(nil, "Ripper")
                local badge = Instance.new("BoolValue", workspace)
                badge.Name = "RipperAchievement"
                badge.Value = true
            end
        end)
        game:GetService("Debris"):AddItem(entity, 5)
    end
end

task.spawn(function() pcall(SPAWNHORROR) end)

		if not breakMove and entity and entity.Parent then
		if camShake and cameraShaker then camShake:Shake(cameraShaker.Presets.Explosion) end
		local lastR = currentRooms:FindFirstChild(tostring(latestRoom.Value))
		if lastR and lastR:FindFirstChild("Door") then
			pcall(function() lastR.Door.ClientOpen:FireServer() end)
		end
		slam:Play()
		task.wait(1)
		entityPart.Anchored = false
		entityPart.CanCollide = false

		if getgenv().GrantHardcoreAchievement then
			getgenv().GrantHardcoreAchievement("Ripper")
		end

		game:GetService("Debris"):AddItem(entity, 5)
	end
end

task.spawn(function() pcall(SPAWNHORROR) end)
