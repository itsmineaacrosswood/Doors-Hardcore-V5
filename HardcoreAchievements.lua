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
		Title = "Last Chance to Look Away",
		Desc = "Why are you running?",
		Reason = "Encounter Dear God.",
		Image = "rbxassetid://11394027261"
	},
	Silence = {
		Title = "Eyes Closed Ears Open",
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
