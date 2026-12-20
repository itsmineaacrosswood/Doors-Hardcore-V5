local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local imgBase = "https://" .. ghHost .. "/Francisco1692qzd/AchievementsImages/main/"

local function ImageLoader(rawUrl, fallbackId)
    if not (writefile and getcustomasset and request) then
        return fallbackId
    end
    local hash = 0
    for i = 1, #rawUrl do
        hash = (hash * 31 + string.byte(rawUrl, i)) % 2^32
    end
    local fileName = "HardcoreAchImg_" .. tostring(hash) .. ".png"
    local okFile, exists = pcall(function() return isfile and isfile(fileName) end)
    if okFile and exists then
        local okAsset, asset = pcall(getcustomasset, fileName)
        if okAsset and asset then return asset end
    end
    local okReq, res = pcall(function() return request({Url = rawUrl, Method = "GET"}) end)
    if not okReq or not res or res.StatusCode ~= 200 or not res.Body then
        return fallbackId
    end
    pcall(writefile, fileName, res.Body)
    local okAsset, asset = pcall(getcustomasset, fileName)
    return (okAsset and asset) or fallbackId
end

local FALLBACK_ICON = "rbxassetid://11394027261"
local Door100Image = ImageLoader(imgBase .. "Door100Achievement.png", FALLBACK_ICON)
local silenceImage = ImageLoader(imgBase .. "silenceachievement.png", FALLBACK_ICON)
local MultimonsterImage = ImageLoader(imgBase .. "a60achievement.png", FALLBACK_ICON)

local AchievementsData = {
    HardcoreSurvivor = {
        Title = "HARDCORE SURVIVOR",
        Desc = "You survived the 100 rooms of Hardcore!",
        Reason = "Survive until Room 100. Congrats!",
        Image = Door100Image
    },
    Shocker = {
        Title = "Shocking Experience",
        Desc = "Look at me.",
        Reason = "Encounter Shocker.",
        Image = "rbxassetid://94319277869668"
    },
    Rebound = {
        Title = "Out of Many Rebounds",
        Desc = "Back for more!",
        Reason = "Encounter Rebound.",
        Image = "rbxassetid://14889947785"
    },
    Ripper = {
        Title = "Torn Apart",
        Desc = "Don't Leave Too Early.",
        Reason = "Encounter Ripper.",
        Image = "rbxassetid://12231244908"
    },
    DeerGod = {
        Title = "Running for my life",
        Desc = "Why are you running?",
        Reason = "Encounter Dear God.",
        Image = "rbxassetid://11394027261"
    },
    Silence = {
        Title = "Careful Listener",
        Desc = "Shhh.. do you hear that?",
        Reason = "Successfully encounter Silence",
        Image = silenceImage
    },
    Multimonster = {
        Title = "A Nostalgic Fright",
        Desc = "So many familiar faces!",
        Reason = "Encounter Multimonster (known as A-60).",
        Image = MultimonsterImage
    }
}

local currentData = nil
local replaceActive = false

local function hookCardOnly(card)
    for _, obj in ipairs(card:GetDescendants()) do
        if obj:IsA("TextLabel") then
            local function fixText()
                if not currentData then return end
                if obj.Text == "Out Of My Way" then
                    obj.Text = currentData.Title
                elseif obj.Text == "I'm walkin' here!" then
                    obj.Text = currentData.Desc
                elseif obj.Text == "Successfully survive Rush." then
                    obj.Text = currentData.Reason
                end
            end
            fixText()
            obj:GetPropertyChangedSignal("Text"):Connect(fixText)
        elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            local hasAspect = obj:FindFirstChildOfClass("UIAspectRatioConstraint") ~= nil
            local isSquareSize = (obj.Size.X.Scale > 0 and obj.Size.X.Scale <= 0.35) or (obj.Size.X.Offset > 0 and obj.Size.X.Offset <= 100)

            local function fixImg()
                if not currentData then return end
                if obj.ScaleType == Enum.ScaleType.Slice then
                    return
                end
                if hasAspect or isSquareSize or obj.Image:find("10716368344") then
                    if obj.Image ~= "" and obj.Image ~= currentData.Image then
                        obj.Image = currentData.Image
                        obj.ImageTransparency = 0
                    end
                else
                    obj.Image = ""
                    obj.ImageTransparency = 1
                end
            end
            fixImg()
            obj:GetPropertyChangedSignal("Image"):Connect(fixImg)
        end
    end
end

playerGui.DescendantAdded:Connect(function(obj)
    if not replaceActive then return end
    if obj:IsA("TextLabel") then
        local function onTitle()
            if obj.Text == "Out Of My Way" then
                local card = obj.Parent and obj.Parent.Parent
                if card then
                    hookCardOnly(card)
                end
            end
        end
        onTitle()
        obj:GetPropertyChangedSignal("Text"):Connect(onTitle)
    end
end)

local Unlocked = {}
local Queue = {}
local isShowing = false

local function ProcessQueue()
    if isShowing or #Queue == 0 then return end
    isShowing = true

    while #Queue > 0 do
        local id = table.remove(Queue, 1)
        local data = AchievementsData[id]
        local mod = playerGui:FindFirstChild("AchievementUnlock", true)
        if data and mod then
            currentData = data
            replaceActive = true
            pcall(function()
                require(mod)(nil, "SurviveRush")
            end)
            task.wait(5.5)
            replaceActive = false
            currentData = nil
        end
    end

    isShowing = false
end

local function GrantAchievement(id)
    if Unlocked[id] or not AchievementsData[id] then return end
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end

    Unlocked[id] = true
    table.insert(Queue, id)
    task.spawn(ProcessQueue)
end

local activeShocker = nil
task.spawn(function()
    while not Unlocked["Shocker"] do
        task.wait(0.2)
        local target = workspace:FindFirstChild("OOGA BOOGAAAA", true)
        if target and target ~= activeShocker then
            activeShocker = target
            local scream = target:FindFirstChild("HORROR SCREAM 15")
            task.spawn(function()
                while target and target.Parent and not Unlocked["Shocker"] do
                    task.wait(0.1)
                    if not target.Anchored then
                        task.wait(0.6)
                        GrantAchievement("Shocker")
                        break
                    end
                    if scream and scream:IsA("Sound") and scream.IsPlaying then
                        task.wait(0.8)
                        GrantAchievement("Shocker")
                        break
                    end
                end
            end)
        end
    end
end)

local activeTrackers = {}

local function findRipperPart()
    local ripe = workspace:FindFirstChild("Ripe", true)
    if ripe and ripe:IsA("BasePart") then return ripe end
    for _, s in ipairs(workspace:GetDescendants()) do
        if s:IsA("Sound") and tostring(s.SoundId):find("6963538865") and math.abs(s.PlaybackSpeed - 0.37) < 0.05 then
            if s.Parent and s.Parent:IsA("BasePart") then
                return s.Parent
            end
        end
    end
    return nil
end

local function findReboundPart()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj:IsA("Decal") or obj:IsA("ParticleEmitter")) and tostring(obj.Texture):find("10914800940") then
            local p = obj.Parent
            while p and p ~= workspace and not p:IsA("BasePart") do
                p = p.Parent
            end
            if p and p:IsA("BasePart") then return p end
        end
    end
    return nil
end

local function findDeerGodModel()
    for _, child in ipairs(workspace:GetChildren()) do
        if child:IsA("Model") and not Players:GetPlayerFromCharacter(child) then
            local n = child.Name:lower()
            if n == "deergod" or n == "deer god" or n == "deergodmodel" then
                return child
            end
        end
    end
    for _, s in ipairs(workspace:GetChildren()) do
        if s:IsA("Sound") and tostring(s.SoundId):find("deergodchase_") then
            for _, child in ipairs(workspace:GetChildren()) do
                if child:IsA("Model") and not Players:GetPlayerFromCharacter(child) and child ~= workspace:FindFirstChild("CurrentRooms") then
                    local bp = child:FindFirstChildWhichIsA("BasePart")
                    if bp and bp.Anchored and not bp.CanCollide then
                        return child
                    end
                end
            end
        end
    end
    return nil
end

task.spawn(function()
    while true do
        task.wait(0.3)

        if not Unlocked["Ripper"] and not activeTrackers["Ripper"] then
            local ripPart = findRipperPart()
            if ripPart then
                activeTrackers["Ripper"] = true
                task.spawn(function()
                    task.wait(8)
                    while ripPart and ripPart.Parent and ripPart.Anchored do
                        task.wait(0.15)
                    end
                    activeTrackers["Ripper"] = false
                    GrantAchievement("Ripper")
                end)
            end
        end

        if not Unlocked["Rebound"] and not activeTrackers["Rebound"] then
            local rebPart = findReboundPart()
            if rebPart then
                activeTrackers["Rebound"] = true
                task.spawn(function()
                    local waveCount = 0
                    while waveCount < 4 do
                        local cur = findReboundPart()
                        if cur then
                            waveCount += 1
                            while cur and cur.Parent and cur.Anchored do
                                task.wait(0.15)
                            end
                            if waveCount >= 4 then break end
                            task.wait(1.5)
                        else
                            task.wait(0.3)
                        end
                    end
                    activeTrackers["Rebound"] = false
                    GrantAchievement("Rebound")
                end)
            end
        end

        if not Unlocked["DeerGod"] and not activeTrackers["DeerGod"] then
            local dg = findDeerGodModel()
            if dg then
                activeTrackers["DeerGod"] = true
                task.spawn(function()
                    local bp = dg:FindFirstChildWhichIsA("BasePart")
                    task.wait(4)
                    local lastY = bp and bp.Position.Y or 0
                    while dg and dg.Parent and bp do
                        task.wait(0.2)
                        local curY = bp.Position.Y
                        if (lastY - curY) > 6 then
                            break
                        end
                        lastY = curY
                    end
                    activeTrackers["DeerGod"] = false
                    GrantAchievement("DeerGod")
                end)
            end
        end

        if not Unlocked["Silence"] and not activeTrackers["Silence"] then
            local silModel = nil
            for _, child in ipairs(workspace:GetChildren()) do
                if child:IsA("Model") and (child.Name == "Silence" or child.Name == "oldSilence") and child:FindFirstChild("RushNew") then
                    silModel = child
                    break
                end
            end
            if not silModel then
                for _, s in ipairs(workspace:GetDescendants()) do
                    if s:IsA("Sound") and tostring(s.SoundId):find("9113731969") and s.IsPlaying then
                        silModel = s.Parent
                        break
                    end
                end
            end
            if silModel then
                activeTrackers["Silence"] = true
                task.spawn(function()
                    local bp = silModel:IsA("BasePart") and silModel or silModel:FindFirstChildWhichIsA("BasePart")
                    task.wait(4)
                    local lastY = bp and bp.Position.Y or 0
                    while silModel and silModel.Parent and bp do
                        task.wait(0.2)
                        local curY = bp.Position.Y
                        if (lastY - curY) > 6 then
                            break
                        end
                        lastY = curY
                    end
                    activeTrackers["Silence"] = false
                    GrantAchievement("Silence")
                end)
            end
        end
    end
end)

local gameData = ReplicatedStorage:FindFirstChild("GameData")
local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
if latestRoom then
    latestRoom.Changed:Connect(function(room)
        if room >= 100 then
            task.wait(3)
            GrantAchievement("HardcoreSurvivor")
        end
    end)
end

getgenv().GrantHardcoreAchievement = GrantAchievement
print("Hardcore Achievements Loaded")
