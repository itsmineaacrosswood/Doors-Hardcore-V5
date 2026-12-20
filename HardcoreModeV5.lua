-- Welcome
task.spawn(function()
    local caption = game.Players.LocalPlayer:WaitForChild("PlayerGui").MainUI.MainFrame.Caption
    caption.TextColor3 = Color3.fromRGB(176, 156, 2)

    task.wait(1)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Loaded", true)
    
    game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
    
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
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Sprint.lua"))()

task.wait(1)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/LightsFromDoorsHardcore.lua"))()

task.wait(1)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/HardcoreAchievements.lua"))()

task.wait(0.3)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/HardcoreChristmasTheme.lua"))()

-- Shocker
coroutine.wrap(function()
    while true do
        task.wait(50)
        loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Shocker.lua"))()
    end
end)()

-- Ripper
coroutine.wrap(function()
    while true do
        task.wait(200)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Ripper.lua"))()
    end
end)()

-- Cease
coroutine.wrap(function()
    while true do
        task.wait(270)
        loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Cease.lua"))()
    end
end)()

-- Frostbite
coroutine.wrap(function()
    while true do
        task.wait(330)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Frostbite.lua"))()
    end
end)()

-- Rebound
coroutine.wrap(function()
    while true do
        task.wait(340)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Rebound.lua"))()
    end
end)()

-- Deergod
coroutine.wrap(function()
    while true do
        task.wait(410)
        loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Deergod.lua"))()
    end
end)()

-- Silence
coroutine.wrap(function()
    while true do
        task.wait(480)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Hardcore-V5/refs/heads/main/Silence.lua"))()
    end
end)()
