-- A-60 (V5)
local G = getgenv()
local rep = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local hints = {
    "You died to who you call A-60...",
    "Since when he could appear lately at the most rarest moment?",
    "He's the fastest entity in the hotel!",
    "Find a safe spot when he arrive."
}

local function loadModel(id)
    for _ = 1, 15 do
        local success, result = pcall(function()
            return game:GetObjects("rbxassetid://" .. tostring(id))
        end)
        if success and result and result[1] then
            return result[1]
        end
        task.wait(0.3)
    end
    return nil
end

G.LoadGithubAudio = function(url)
    if not (writefile and getcustomasset and request) then return nil end
    local baseUrl = url:match("^([^%?]+)") or url
    local hash = 0
    for i = 1, #baseUrl do
        hash = (hash * 31 + string.byte(baseUrl, i)) % 2^32
    end
    local fileName = "a60_audio_" .. tostring(hash) .. ".mp3"

    local okEx, exists = pcall(function() return isfile and isfile(fileName) end)
    if okEx and exists then
        local okLoad, assetId = pcall(getcustomasset, fileName)
        if okLoad and assetId then return assetId end
    end

    local okReq, response = pcall(request, {
        Url = baseUrl .. "?t=" .. math.random(1, 100000),
        Method = "GET",
        Headers = { ["Accept"] = "audio/mpeg, audio/ogg, application/octet-stream" }
    })
    if not okReq or not response or response.StatusCode ~= 200 or not response.Body or #response.Body < 100 then
        return nil
    end

    pcall(writefile, fileName, response.Body)
    local okLoad, assetId = pcall(getcustomasset, fileName)
    if okLoad then return assetId end
    return nil
end

local function PlayA60Jumpscare(player)
    local ids = {
        "rbxassetid://11710144220",
        "rbxassetid://11710147805",
        "rbxassetid://12633510500",
        "rbxassetid://17432116100"
    }
    local domain = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
    local soundUrl = "https://" .. domain .. "/DripCapybara/Doors-Modes/main/HardcoreMode/A-60jumpscare%20(1).mp3"

    local jumpcare = Instance.new("ScreenGui")
    jumpcare.Name = "A60_Jumpscare"
    jumpcare.IgnoreGuiInset = true
    jumpcare.Parent = player:WaitForChild("PlayerGui")

    local redBackground = Instance.new("Frame", jumpcare)
    redBackground.Size = UDim2.new(1, 0, 1, 0)
    redBackground.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    redBackground.BorderSizePixel = 0
    redBackground.BackgroundTransparency = 1
    redBackground.ZIndex = 1

    local faceImg = Instance.new("ImageLabel", jumpcare)
    faceImg.AnchorPoint = Vector2.new(0.5, 0.5)
    faceImg.Position = UDim2.new(0.5, 0, 0.5, 0)
    faceImg.Size = UDim2.new(0.3, 0, 0.5, 0)
    faceImg.BackgroundTransparency = 1
    faceImg.Image = ids[math.random(1, #ids)]
    faceImg.ZIndex = 2

    local snd = Instance.new("Sound", jumpcare)
    local customSnd = G.LoadGithubAudio(soundUrl)
    snd.SoundId = customSnd or "rbxassetid://9125713501"
    snd.Volume = 3
    snd:Play()

    task.spawn(function()
        local waitLimit = 0
        while snd.TimeLength <= 0 and waitLimit < 1.5 do
            waitLimit += task.wait(0.05)
        end
        local totalLen = (snd.TimeLength > 1.8) and (snd.TimeLength - 1.6) or 1.4
        local lungeDuration = 0.2
        local shakeDuration = math.max(totalLen - lungeDuration, 0.5)

        local start = tick()
        while tick() - start < shakeDuration do
            faceImg.Image = ids[math.random(1, #ids)]
            faceImg.Position = UDim2.new(0.5 + math.random(-60, 60) / 1000, 0, 0.5 + math.random(-60, 60) / 1000, 0)
            faceImg.Rotation = math.random(-15, 15)
            redBackground.BackgroundTransparency = (math.random(1, 10) > 5) and 0.2 or 0.8
            task.wait(0.01)
        end

        TweenService:Create(redBackground, TweenInfo.new(0.1), {BackgroundTransparency = 1}):Play()
        local lunge = TweenService:Create(faceImg, TweenInfo.new(lungeDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(2.5, 0, 3.5, 0),
            ImageTransparency = 1
        })
        lunge:Play()
        lunge.Completed:Wait()

        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum:TakeDamage(100) end

        pcall(function()
            local stats = rep:FindFirstChild("GameStats")
            if stats and char and stats:FindFirstChild("Player_" .. char.Name) then
                stats["Player_" .. char.Name].Total.DeathCause.Value = "A-60"
            end
            local rem = rep:FindFirstChild("RemotesFolder") or rep:FindFirstChild("Bricks")
            if rem and rem:FindFirstChild("DeathHint") then
                firesignal(rem.DeathHint.OnClientEvent, hints, "Blue")
            end
        end)

        task.wait(3)
        jumpcare:Destroy()
    end)
end

local function SpawnA60()
    local gameData = rep:WaitForChild("GameData")
    local latestRoom = gameData:WaitForChild("LatestRoom")
    local currentRooms = workspace:WaitForChild("CurrentRooms")
    local player = Players.LocalPlayer

    if latestRoom.Value == 48 or latestRoom.Value == 50 or latestRoom.Value == 99 or latestRoom.Value == 100 then
        return
    end
    for _, sound in ipairs(rep:GetDescendants()) do
        if sound:IsA("Sound") and sound.IsPlaying and (sound.Name:find("Music") or sound.Name == "Shade") then
            return
        end
    end

    local camShake, cameraShaker
    local okShake, mod = pcall(function() return require(rep:WaitForChild("CameraShaker")) end)
    if okShake and mod then
        cameraShaker = mod
        local camera = workspace.CurrentCamera
        camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
            camera.CFrame = camera.CFrame * cf
        end)
        camShake:Start()
    end

    local heightOffset = Vector3.new(0, 3.5, 0)
    local flySpeed = 160
    local randomizedTimes = math.random(4, 9)
    local killed = false

    local entity = loadModel(15972282065)
    if not entity then return end

    for _, obj in ipairs(entity:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Anchored = true
            obj.CanCollide = false
        elseif obj:IsA("Sound") then
            obj:Play()
        end
    end
    entity.Parent = workspace

    local pr = entity:FindFirstChildWhichIsA("BasePart")
    if not pr then entity:Destroy() return end

    local spawnLight = Instance.new("ColorCorrectionEffect", game:GetService("Lighting"))
    spawnLight.Brightness = -0.4
    spawnLight.Saturation = 0.4
    spawnLight.Contrast = -0.5
    spawnLight.TintColor = Color3.fromRGB(255, 0, 0)
    TweenService:Create(spawnLight, TweenInfo.new(8), {
        Brightness = 0,
        Contrast = 0,
        Saturation = 0,
        TintColor = Color3.fromRGB(255, 255, 255)
    }):Play()
    game:GetService("Debris"):AddItem(spawnLight, 8)

    if camShake then
        camShake:ShakeOnce(12, 25, 0.2, 5)
    end

    pcall(function()
        local modFolder = rep:FindFirstChild("ModulesClient")
        if modFolder and modFolder:FindFirstChild("Module_Events") then
            local ev = require(modFolder.Module_Events)
            local r = currentRooms:FindFirstChild(tostring(latestRoom.Value))
            if r and ev.flickerLights then ev.flickerLights(r, 2) end
        end
    end)

    local function buildWaypoints()
        local wps, nums = {}, {}
        for _, r in ipairs(currentRooms:GetChildren()) do
            local n = tonumber(r.Name)
            if n and not (n > latestRoom.Value) then
                table.insert(nums, n)
            end
        end
        table.sort(nums)

        for _, n in ipairs(nums) do
            local room = currentRooms:FindFirstChild(tostring(n))
            if room then
                local nodes = room:FindFirstChild("Nodes")
                local nodeList = nodes and nodes:GetChildren() or {}
                if #nodeList > 0 then
                    table.sort(nodeList, function(a, b) return (tonumber(b.Name) or 0) > (tonumber(a.Name) or 0) end)
                    for _, node in ipairs(nodeList) do
                        table.insert(wps, node.CFrame + heightOffset)
                    end
                else
                    local ent = room:FindFirstChild("RoomEntrance")
                    local ext = room:FindFirstChild("RoomExit")
                    if ent then table.insert(wps, ent.CFrame + heightOffset) end
                    if ext then table.insert(wps, ext.CFrame + heightOffset) end
                    if not ent and not ext then
                        table.insert(wps, room:GetBoundingBox() + heightOffset)
                    end
                end
            end
        end
        return wps
    end

    local initialWps = buildWaypoints()
    if #initialWps > 0 then
        if entity:IsA("Model") then entity:PivotTo(initialWps[1]) else pr.CFrame = initialWps[1] end
    end

        local function canSeeTarget(target, range)
        if killed then return false end
        local hrp = target:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        local origin = pr.Position
        local diff = hrp.Position - origin
        if diff.Magnitude > range then return false end

        local rayParams = RaycastParams.new()
        rayParams.FilterDescendantsInstances = {entity}
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local result = workspace:Raycast(origin, diff.Unit * range, rayParams)
        if result and result.Instance and result.Instance:IsDescendantOf(target) then
            return true
        end
        return false
    end

    task.wait(1)
    local active = true

    task.spawn(function()
        while active and entity and entity.Parent and pr and pr.Parent do
            task.wait(0.08)
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and hrp and hum and hum.Health > 0 then
                if canSeeTarget(char, 70) and not char:GetAttribute("Hiding") then
                    killed = true
                    PlayA60Jumpscare(player)
                end
                local distToPlayer = (pr.Position - hrp.Position).Magnitude
                if not (distToPlayer > 70) and camShake then
                    camShake:ShakeOnce(43, 20, 0.1, 2.3)
                end
            end
        end
    end)

    local function moveAlong(wps, reverse)
        local startIdx = reverse and #wps or 1
        local endIdx = reverse and 1 or #wps
        local step = reverse and -1 or 1

        for idx = startIdx, endIdx, step do
            if not active or not entity or not entity.Parent then break end
            local targetPos = wps[idx].Position
            local startPos = entity:GetPivot().Position
            local dist = (targetPos - startPos).Magnitude
            if dist > 0.5 then
                local duration = math.max(dist / flySpeed, 0.02)
                local elapsed = 0
                while not (elapsed >= duration) and active and entity and entity.Parent do
                    elapsed += RunService.Heartbeat:Wait()
                    local alpha = math.clamp(elapsed / duration, 0, 1)
                    local currentPos = startPos:Lerp(targetPos, alpha)
                    local lookCF = CFrame.lookAt(currentPos, targetPos + Vector3.new(0, 0.001, 0))
                    local finalCF = CFrame.new(currentPos) * lookCF.Rotation
                    if entity:IsA("Model") then entity:PivotTo(finalCF) else pr.CFrame = finalCF end
                end
            end
        end
    end

    for _ = 1, randomizedTimes do
        local wps = buildWaypoints()
        if #wps > 0 then
            moveAlong(wps, false)
            task.wait(0.8)
            moveAlong(wps, true)
            task.wait(0.8)
        end
    end

    active = false
    if entity then entity:Destroy() end

    local domain = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
    local stingUrl = "https://" .. domain .. "/Francisco1692qzd/RevivedOldHardcore/main/Multimonster_sting.mp3.mpeg"
    local stingDissapear = G.LoadGithubAudio(stingUrl)
    if stingDissapear then
        local sting = Instance.new("Sound", workspace)
        sting.SoundId = stingDissapear
        sting.Volume = 2
        sting.PlaybackSpeed = 1.16
        sting:Play()
        game:GetService("Debris"):AddItem(sting, 8)
    end

    pcall(function()
        local mod = player.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules:FindFirstChild("AchievementUnlock")
        if mod and not workspace:FindFirstChild("A60Achievement") and rep:FindFirstChild("ModulesShared") then
            require(mod)(nil, "Multimonster")
            local badge = Instance.new("BoolValue", workspace)
            badge.Name = "A60Achievement"
            badge.Value = true
        end
    end)

    local light = Instance.new("ColorCorrectionEffect", game:GetService("Lighting"))
    light.Brightness, light.Saturation, light.Contrast = -0.4, 0.4, -0.5
    light.TintColor = Color3.fromRGB(255, 0, 0)
    TweenService:Create(light, TweenInfo.new(20), {
        Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.fromRGB(255, 255, 255)
    }):Play()
    game:GetService("Debris"):AddItem(light, 20)
    if camShake then camShake:ShakeOnce(23, 45, 0, 16) end
end

task.spawn(function() pcall(SpawnA60) end)
