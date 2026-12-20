-- Welcome
local latestRoom = game.ReplicatedStorage.GameData.LatestRoom
local cache = {}
local busy = false
local startTime = os.clock()
local MAX_DURATION = 1000

local function isActive()
    return (os.clock() - startTime) < MAX_DURATION
end

local function getScript(url)
    if not cache[url] then
        local ok, res = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and res then
            cache[url] = loadstring(res)
        end
    end
    return cache[url]
end

local function runSafe(url)
    local fn = getScript(url)
    if fn then
        task.spawn(function()
            pcall(fn)
        end)
    end
end

-- Welcome
task.spawn(function()
    local caption = game.Players.LocalPlayer:WaitForChild("PlayerGui").MainUI.MainFrame.Caption
    caption.TextColor3 = Color3.fromRGB(176, 156, 2)

    task.wait(1)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Loaded", true)
    
    latestRoom.Changed:Wait()
    
    caption.TextColor3 = Color3.fromRGB(255, 0, 0)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Hardcore Initiated.", true)
    task.wait(4)
    
    caption.TextColor3 = Color3.fromRGB(255, 115, 115)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Original made by Noonie & Ping", true)
    task.wait(3)
    
    caption.TextColor3 = Color3.fromRGB(164, 255, 156)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Recreation made by Sunetax (Fix old scripts) and  Francisco1692 (got old scripts)", true)
    task.wait(5)

    caption.TextColor3 = Color3.fromRGB(164, 255, 156)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Have fun! (you wont)", true)
end)

task.wait(1)
runSafe("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Sprint.lua")

task.wait(1)
runSafe("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/LightsFromDoorsHardcore.lua")

task.wait(1)
runSafe("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/HardcoreAchievements.lua")

task.wait(0.3)
runSafe("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/HardcoreChristmasTheme.lua")

-- Shocker
coroutine.wrap(function()
    local url = "https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Shocker.lua"
    getScript(url)
    while isActive() do
        task.wait(53)
        if not isActive() then break end
        latestRoom.Changed:Wait()
        if not isActive() then break end
        while busy and isActive() do task.wait(2) end
        if not isActive() then break end
        busy = true
        runSafe(url)
        task.wait(4)
        busy = false
    end
end)()

-- Ripper
coroutine.wrap(function()
    local url = "https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Ripper.lua"
    getScript(url)
    while isActive() do
        task.wait(211)
        if not isActive() then break end
        latestRoom.Changed:Wait()
        if not isActive() then break end
        while busy and isActive() do task.wait(2) end
        if not isActive() then break end
        busy = true
        runSafe(url)
        task.wait(6)
        busy = false
    end
end)()

-- Cease
coroutine.wrap(function()
    local url = "https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Cease.lua"
    getScript(url)
    while isActive() do
        task.wait(277)
        if not isActive() then break end
        latestRoom.Changed:Wait()
        if not isActive() then break end
        while busy and isActive() do task.wait(2) end
        if not isActive() then break end
        busy = true
        runSafe(url)
        task.wait(6)
        busy = false
    end
end)()

-- Frostbite
coroutine.wrap(function()
    local url = "https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Frostbite.lua"
    getScript(url)
    while isActive() do
        task.wait(337)
        if not isActive() then break end
        latestRoom.Changed:Wait()
        if not isActive() then break end
        while busy and isActive() do task.wait(2) end
        if not isActive() then break end
        busy = true
        runSafe(url)
        task.wait(6)
        busy = false
    end
end)()

-- Rebound
coroutine.wrap(function()
    local url = "https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Rebound.lua"
    getScript(url)
    while isActive() do
        task.wait(353)
        if not isActive() then break end
        latestRoom.Changed:Wait()
        if not isActive() then break end
        while busy and isActive() do task.wait(2) end
        if not isActive() then break end
        busy = true
        runSafe(url)
        task.wait(6)
        busy = false
    end
end)()

-- Deergod
coroutine.wrap(function()
    local url = "https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Deergod.lua"
    getScript(url)
    while isActive() do
        task.wait(419)
        if not isActive() then break end
        latestRoom.Changed:Wait()
        if not isActive() then break end
        while busy and isActive() do task.wait(2) end
        if not isActive() then break end
        busy = true
        runSafe(url)
        task.wait(6)
        busy = false
    end
end)()

-- Silence
coroutine.wrap(function()
    local url = "https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Silence.lua"
    getScript(url)
    while isActive() do
        task.wait(487)
        if not isActive() then break end
        latestRoom.Changed:Wait()
        if not isActive() then break end
        while busy and isActive() do task.wait(2) end
        if not isActive() then break end
        busy = true
        runSafe(url)
        task.wait(6)
        busy = false
    end
end)()
