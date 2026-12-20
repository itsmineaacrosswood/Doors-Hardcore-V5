local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local mainUI = playerGui:WaitForChild("MainUI", 10)
if not mainUI then return end

local achievementModule = mainUI:FindFirstChild("AchievementUnlock", true)
if not achievementModule then return end

local modulesShared = ReplicatedStorage:FindFirstChild("ModulesShared")
if not modulesShared then return end

local achievementsObj = modulesShared:FindFirstChild("Achievements")
if not achievementsObj then return end

local dataModule = require(achievementsObj)

local function ImageLoader(url, fallbackId)
    if not (writefile and getcustomasset and request) then
        return fallbackId
    end
    
    local rawUrl = url:gsub("github.com", "raw.githubusercontent.com"):gsub("/blob/", "/")
    
    local function generateFileName(u)
        local hash = 0
        for i = 1, #u do
            hash = (hash * 31 + string.byte(u, i)) % 2^32
        end
        return "LoadedImageAchievement_" .. tostring(hash) .. ".png"
    end
    
    local fileName = generateFileName(rawUrl)
    
    local success, exists = pcall(function()
        return isfile and isfile(fileName)
    end)
    
    if success and exists then
        local ok, asset = pcall(getcustomasset, fileName)
        if ok and asset then return asset end
    end
    
    local reqOk, response = pcall(function()
        return request({Url = rawUrl, Method = "GET"})
    end)
    
    if not reqOk or not response or response.StatusCode ~= 200 or not response.Body then
        return fallbackId
    end
    
    writefile(fileName, response.Body)
    local ok, asset = pcall(getcustomasset, fileName)
    return (ok and asset) or fallbackId
end

local FALLBACK_ICON = "rbxassetid://11394027261"

local Door100Image = ImageLoader("https://github.com/Francisco1692qzd/AchievementsImages/blob/main/Door100Achievement.png", FALLBACK_ICON)
local silenceImage = ImageLoader("https://github.com/Francisco1692qzd/AchievementsImages/blob/main/silenceachievement.png", FALLBACK_ICON)
local MultimonsterImage = ImageLoader("https://github.com/Francisco1692qzd/AchievementsImages/blob/main/a60achievement.png", FALLBACK_ICON)

dataModule["HardcoreSurvivor"] = {
	GetInfo = function()
		return {
			Title = "HARDCORE SURVIVOR",
			Desc = "You survived the 100 rooms of Hardcore!",
			Reason = "Survive until Room 100. Congrats!",
			Image = Door100Image,
			Prize = {
				Knobs = 50,
				Stardust = 1
			}
		}
	end
}

dataModule["Shocker"] = {
	GetInfo = function()
		return {
			Title = "Shocking Experience",
			Desc = "Look at me.",
			Reason = "Encounter Shocker.",
			Image = "rbxassetid://94319277869668"
		}
	end
}

dataModule["Rebound"] = {
	GetInfo = function()
		return {
			Title = "Out of Many Rebounds",
			Desc = "Back for more!",
			Reason = "Encounter Rebound.",
			Image = "rbxassetid://14889947785"
		}
	end
}

dataModule["Ripper"] = {
	GetInfo = function()
		return {
			Title = "Torn Apart",
			Desc = "Don't Leave Too Early.",
			Reason = "Encounter Ripper.",
			Image = "rbxassetid://12231244908"
		}
	end
}

dataModule["DeerGod"] = {
	GetInfo = function()
		return {
			Title = "Running for my life",
			Desc = "Why are you running?",
			Reason = "Encounter Dear God.",
			Image = "rbxassetid://11394027261"
		}
	end
}

dataModule["Silence"] = {
	GetInfo = function()
		return {
			Title = "Careful Listener",
			Desc = "Shhh.. do you hear that?",
			Reason = "Successfully encounter Silence",
			Image = silenceImage
		}
	end
}

dataModule["Multimonster"] = {
	GetInfo = function()
		return {
			Title = "A Nostalgic Fright",
			Desc = "So many familiar faces!",
			Reason = "Encounter Multimonster (known as A-60).",
			Image = MultimonsterImage
		}
	end
}

print("Achievements Created Successfully")
