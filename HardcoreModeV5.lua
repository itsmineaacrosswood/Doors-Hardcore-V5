local latestRoom = game.ReplicatedStorage.GameData.LatestRoom
local cache = {}
local busy = false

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
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Made by Noonie (Scripter & Modeler) and Ping (Scripter)", true)
    task.wait(3)
    
    caption.TextColor3 = Color3.fromRGB(164, 255, 156)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Fix version made by Sunetax (Fix old scripts) and  Francisco1692 (got old scripts)", true)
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
    while true do
        task.wait(53)
        latestRoom.Changed:Wait()
        while busy do task.wait(2) end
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
    while true do
        task.wait(211)
        latestRoom.Changed:Wait()
        while busy do task.wait(2) end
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
    while true do
        task.wait(277)
        latestRoom.Changed:Wait()
        while busy do task.wait(2) end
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
    while true do
        task.wait(337)
        latestRoom.Changed:Wait()
        while busy do task.wait(2) end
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
    while true do
        task.wait(353)
        latestRoom.Changed:Wait()
        while busy do task.wait(2) end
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
    while true do
        task.wait(419)
        latestRoom.Changed:Wait()
        while busy do task.wait(2) end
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
    while true do
        task.wait(487)
        latestRoom.Changed:Wait()
        while busy do task.wait(2) end
        busy = true
        runSafe(url)
        task.wait(6)
        busy = false
    end
end)()
