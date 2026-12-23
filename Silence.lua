-- Silence (V5)
local G = getgenv()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

G.LoadGithubModel = function(url)
    if not (writefile and getcustomasset and request) then return nil end

    local function generateFileName(u)
        local hash = 0
        for i = 1, #u do
            hash = (hash * 31 + string.byte(u, i)) % 2^32
        end
        return "silence_v2_" .. tostring(hash) .. ".rbxm"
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

local function CreateFallbackSilence()
    local model = Instance.new("Model")
    model.Name = "Silence"
    local part = Instance.new("Part")
    part.Name = "RushNew"
    part.Size = Vector3.new(5, 5, 5)
    part.Transparency = 1
    part.Anchored = true
    part.CanCollide = false
    part.Parent = model

    local att = Instance.new("Attachment", part)
    att.Name = "Attachment"

    local pe = Instance.new("ParticleEmitter", att)
    pe.Name = "BlackTrail"
    pe.Texture = "rbxassetid://11514957351"
    pe.Rate = 35
    pe.Lifetime = NumberRange.new(0.4, 0.8)
    pe.Speed = NumberRange.new(1, 4)
    pe.Size = NumberSequence.new(4)
    pe.LockedToPart = true

    local snd = Instance.new("Sound", part)
    snd.Name = "PlaySound"
    snd.SoundId = "rbxassetid://9113731969"
    snd.Looped = true
    snd.Volume = 0.8
    snd:Play()

    return model
end

local function Silence()
    local currentRooms = workspace:WaitForChild("CurrentRooms")
    local gameData = ReplicatedStorage:WaitForChild("GameData")
    local latestRoom = gameData:WaitForChild("LatestRoom")
    local player = Players.LocalPlayer

    local flySpeed = 15
    local heightOffset = Vector3.new(0, 3.8, 0)
    local killed = false

    local moduleEvents = nil
    pcall(function()
        local folder = ReplicatedStorage:FindFirstChild("ModulesClient") or ReplicatedStorage:FindFirstChild("ModuleClients")
        if folder and folder:FindFirstChild("Module_Events") then
            moduleEvents = require(folder.Module_Events)
        end
    end)

    local domain = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
    local rawUrl = "https://" .. domain .. "/Francisco1692qzd/RevivedOldHardcore/main/oldSilence.rbxm"

    local entity = (G.LoadGithubModel and G.LoadGithubModel(rawUrl)) or CreateFallbackSilence()
    if not entity then return end

    for _, obj in ipairs(entity:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Anchored = true
            obj.CanCollide = false
        elseif obj:IsA("BodyMover") then
            obj:Destroy()
        elseif obj:IsA("Sound") then
            obj.Looped = true
            obj:Play()
        end
    end
    entity.Parent = workspace

    local entityPart = entity:FindFirstChild("RushNew") or entity:FindFirstChildWhichIsA("BasePart")
    if not entityPart then entity:Destroy() return end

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
                for v = 1, #nodeChildren do
                    local n = nodes:FindFirstChild(tostring(v))
                    if n then table.insert(waypoints, {cf = n.CFrame + heightOffset, room = room}) end
                end
            else
                local entrance = room:FindFirstChild("RoomEntrance")
                local exit = room:FindFirstChild("RoomExit")
                if entrance then table.insert(waypoints, {cf = entrance.CFrame + heightOffset, room = room}) end
                if exit then table.insert(waypoints, {cf = exit.CFrame + heightOffset, room = room}) end
                if not entrance and not exit then
                    table.insert(waypoints, {cf = room:GetBoundingBox() + heightOffset, room = room})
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

    task.wait(1)
    local active = true

    task.spawn(function()
        while active and entity and entity.Parent and entityPart and entityPart.Parent do
            task.wait(0.15)
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and hum and hum.Health > 0 then
                if canSeeTarget(char, 50) and not char:GetAttribute("Hiding") then
                    hum:TakeDamage(100)
                    pcall(function()
                        ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Silence"
                        local hints = {
                            "You died to who you call Silence...",
                            "Its heard when you're quiet!",
                            "It's definitely not recommended to run... but run if you can!",
                            "Hiding in a far away spot should be safer."
                        }
                        local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
                        if rem then firesignal(rem.DeathHint.OnClientEvent, hints, "Blue") end
                    end)
                end
            end
        end
    end)

    local shatteredRooms = {}
    for idx = 2, #waypoints do
        if not entity or not entity.Parent then break end
        local wp = waypoints[idx]
        if wp.room and not shatteredRooms[wp.room] then
            shatteredRooms[wp.room] = true
            if moduleEvents and moduleEvents.shatter then
                pcall(function() moduleEvents.shatter(wp.room) end)
            end
        end

        local startPos = entity:GetPivot().Position
        local targetPos = wp.cf.Position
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
    local sinkStart = entity:GetPivot()
    local sinkTime = 0
    while sinkTime < 1.5 and entity and entity.Parent do
        sinkTime += RunService.Heartbeat:Wait()
        local sinkCF = sinkStart * CFrame.new(0, -80 * math.clamp(sinkTime / 1.5, 0, 1), 0)
        if entity:IsA("Model") then entity:PivotTo(sinkCF) else entityPart.CFrame = sinkCF end
    end

    if entity then entity:Destroy() end

    pcall(function()
        local mod = player.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules:FindFirstChild("AchievementUnlock")
        if mod and not workspace:FindFirstChild("SilenceAchievement") and ReplicatedStorage:FindFirstChild("ModulesShared") then
            require(mod)(nil, "Silence")
            local badge = Instance.new("BoolValue", workspace)
            badge.Name = "SilenceAchievement"
            badge.Value = true
        end
    end)
end

task.spawn(function() pcall(Silence) end)

	if getgenv().GrantHardcoreAchievement then
		getgenv().GrantHardcoreAchievement("Silence")
end
