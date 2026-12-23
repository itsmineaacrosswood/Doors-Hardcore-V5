-- Rebound Fixed (V5)
local G = getgenv()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remotesFolder = nil

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local baseF = "https://" .. ghHost .. "/Francisco1692qzd/"
local MODEL_URL = baseF .. "Doors-Hotel-Hardcore/main/rebounderlol.rbxm"
local MOVE_SND_URL = baseF .. "RevivedOldHardcore/main/MovingRebound.mp3"
local JS_SND_URL = baseF .. "RevivedOldHardcore/main/JumpscareReb.mp3"
local WARN_SND_URL = baseF .. "RevivedOldHardcore/main/Warning.mp3"

G.LoadGithubAudio = function(url)
	if not (writefile and getcustomasset and request) then return nil end

	local function generateFileName(u)
		local hash = 0
		for i = 1, #u do
			hash = (hash * 31 + string.byte(u, i)) % 2^32
		end
		return "rebound_fix_" .. tostring(hash) .. ".mp3"
	end

	local fileName = generateFileName(url)
	local success, exists = pcall(function() return isfile and isfile(fileName) end)

	if success and exists then
		local assetSuccess, assetId = pcall(function() return getcustomasset(fileName) end)
		if assetSuccess then return assetId end
	end

	local response = request({
		Url = url,
		Method = "GET",
		Headers = { ["Accept"] = "audio/mpeg, audio/ogg, application/octet-stream" }
	})

	if not response or response.StatusCode ~= 200 then return nil end
	writefile(fileName, response.Body)

	local ok, assetId = pcall(function() return getcustomasset(fileName) end)
	return ok and assetId or nil
end

G.LoadGithubModel = function(url)
	if not (writefile and getcustomasset and request) then return nil end

	local function generateFileName(u)
		local hash = 0
		for i = 1, #u do
			hash = (hash * 31 + string.byte(u, i)) % 2^32
		end
		return "rebound_" .. tostring(hash) .. ".rbxm"
	end

	local fileName = generateFileName(url)
	local success, exists = pcall(function() return isfile and isfile(fileName) end)

	if success and exists then
		local assetId = getcustomasset(fileName)
		local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
		if loadSuccess and result then return result end
	end

	local response = request({Url = url, Method = "GET"})
	if not response or response.StatusCode ~= 200 then return nil end

	writefile(fileName, response.Body)
	local assetId = getcustomasset(fileName)
	local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
	return loadSuccess and result or nil
end

local function Rebound()
	local repStorage = game.ReplicatedStorage
	local gameData = repStorage.GameData
	local latestRoom = gameData.LatestRoom
	local plusRoom = latestRoom.Value + 1
	local currentRooms = workspace.CurrentRooms
	local killed = false
	local speed = 2
	local entity = nil
	local cameraShaker = require(game.ReplicatedStorage.CameraShaker)
	local camera = workspace.CurrentCamera

	local camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
		camera.CFrame = camera.CFrame * cf
	end)
	camShake:Start()

	if G.LoadGithubModel then
		entity = G.LoadGithubModel(MODEL_URL)
		if entity then entity.Parent = workspace end
	end

	if not entity then return end

	local function GetLastRoom()
		return currentRooms:FindFirstChild(plusRoom)
	end
	local entityPart = entity.PrimaryPart or entity:FindFirstChildWhichIsA("BasePart")
	entityPart.CFrame = GetLastRoom().RoomExit.CFrame + Vector3.new(0, 0.6, 0)
	entityPart.CanCollide = false
	entityPart.Anchored = true
	task.wait(4)

	if workspace:FindFirstChild("SeekMovingNewClone") or workspace:FindFirstChild("SeekMoving") then
		entityPart.CanCollide = false
		entityPart.Anchored = false
		return
	end

	local rebmoving = G.LoadGithubAudio(MOVE_SND_URL)
	local moving = Instance.new("Sound")
	if rebmoving then moving.SoundId = rebmoving end
	moving.Parent = entityPart
	moving.Volume = 10
	moving:Play()

	local function isBossActive()
		local room = latestRoom.Value
		if room == 50 or room == 100 then return true end
		if workspace:FindFirstChild("SeekMovingNewClone") or workspace:FindFirstChild("SeekMoving") then return true end
		for _, sound in pairs(game.ReplicatedStorage:GetChildren()) do
			if sound:IsA("Sound") and sound.IsPlaying and (sound.Name:find("Music") or sound.Name == "Shade") then
				return true
			end
		end
		return false
	end

	local function canSeeTarget(target, size)
		if killed == true or isBossActive() then return false end
		local origin = entityPart.Position
		local direction = (target.HumanoidRootPart.Position - origin).unit * size
		local ray = Ray.new(origin, direction)
		local hit = workspace:FindPartOnRay(ray, entityPart)
		if hit and hit:IsDescendantOf(target) then
			killed = true
			return true
		end
		return false
	end

	task.spawn(function()
		while entityPart and entityPart.Parent and entity and entity.Parent do
			task.wait(0.25)
			local v = game.Players.LocalPlayer
			if v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
				if canSeeTarget(v.Character, 50) and not v.Character:GetAttribute("Hiding") then
					moving:Stop()
					local ReboundJs = Instance.new("ScreenGui")
					local Static = Instance.new("ImageLabel")
					local ReboundImg = Instance.new("ImageLabel")
					local JSSIZE = Instance.new("ImageLabel")

					ReboundJs.Name = "ReboundJs"
					ReboundJs.Parent = v:WaitForChild("PlayerGui")

					Static.Name = "Static"
					Static.Parent = ReboundJs
					Static.BackgroundTransparency = 1
					Static.Size = UDim2.new(11, 0, 111, 0)
					Static.Image = "rbxassetid://236543215"
					Static.ImageTransparency = 1

					ReboundImg.Name = "Rebound"
					ReboundImg.Parent = ReboundJs
					ReboundImg.BackgroundTransparency = 1
					ReboundImg.Position = UDim2.new(0.4866, 0, 0.4793, 0)
					ReboundImg.Size = UDim2.new(0.0267, 0, 0.0387, 0)
					ReboundImg.Image = "rbxassetid://10914800940"

					JSSIZE.Name = "JSSIZE"
					JSSIZE.Parent = ReboundJs
					JSSIZE.BackgroundTransparency = 1
					JSSIZE.Position = UDim2.new(-0.586, 0, -1.251, 0)
					JSSIZE.Size = UDim2.new(2.128, 0, 3.081, 0)
					JSSIZE.Visible = false
					JSSIZE.Image = "rbxassetid://10914800940"

					task.spawn(function()
						while ReboundJs and ReboundJs.Parent do
							Static.Image = "rbxassetid://236543215"
							task.wait(0.04)
							Static.Rotation = 0
							task.wait(0.04)
							Static.Rotation = 180
							task.wait(0.04)
							Static.Image = "rbxassetid://236777652"
							task.wait(0.04)
							Static.Rotation = 0
							task.wait(0.04)
							Static.Rotation = 180
							task.wait(0.04)
						end
					end)

					task.spawn(function()
						local Plr = game.Players.LocalPlayer
						local gui = ReboundJs
						local jspos = gui.JSSIZE
						local rebjumpscare = G.LoadGithubAudio(JS_SND_URL)
						local jumpscare = Instance.new("Sound")
						if rebjumpscare then jumpscare.SoundId = rebjumpscare end
						jumpscare.Parent = workspace
						jumpscare.Volume = 5
						jumpscare:Play()
						game.Debris:AddItem(jumpscare, 10)

						game.TweenService:Create(Static, TweenInfo.new(0.5), {ImageTransparency = 0.8}):Play()
						game.TweenService:Create(ReboundImg, TweenInfo.new(0.5), {Size = jspos.Size, Position = jspos.Position}):Play()
						task.spawn(function()
							task.wait(0.3)
							Plr.Character:FindFirstChildWhichIsA("Humanoid"):TakeDamage(100)
							game.ReplicatedStorage.GameStats["Player_" .. Plr.Character.Name].Total.DeathCause.Value = "Rebound"
							local hints = {
								"You died to the entity designated as Rebound...",
								"He could trick you by coming through the next doors in the next few seconds!",
								"Whenever this happens, do not go forward, stay on your desired hiding spot!"
							}
							if ReplicatedStorage:FindFirstChild("RemotesFolder") then
								remotesFolder = ReplicatedStorage:FindFirstChild("RemotesFolder")
								firesignal(remotesFolder.DeathHint.OnClientEvent, hints, "Blue")
							elseif ReplicatedStorage:FindFirstChild("Bricks") then
								remotesFolder = ReplicatedStorage:FindFirstChild("Bricks")
								firesignal(remotesFolder.DeathHint.OnClientEvent, hints)
							end
						end)
						task.wait(0.5)
						game.TweenService:Create(Static, TweenInfo.new(1), {ImageTransparency = 1}):Play()
						game.TweenService:Create(ReboundImg, TweenInfo.new(0.3), {ImageTransparency = 1}):Play()
						task.wait(1)
						gui:Destroy()
					end)
				end

				if entityPart and not ((entityPart.Position - v.Character.HumanoidRootPart.Position).Magnitude > 60) then
					camShake:Start()
					camShake:ShakeOnce(14, 9, 0, 2, 1, 6)
				end
			end
		end
	end)

	for i = latestRoom.Value, 1, -1 do
		if currentRooms:FindFirstChild(i) then
			local room = currentRooms[i]
			if room and room:FindFirstChild("RoomEntrance") then
				local abc = room:FindFirstChild("RoomEntrance")
				local jerk = game.TweenService:Create(entityPart, TweenInfo.new(speed, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {CFrame = abc.CFrame + Vector3.new(0, 0.9, 0)})
				jerk:Play()
				jerk.Completed:Wait()
			end
		end
	end

	entityPart.Anchored = false
	entityPart.CanCollide = false
	game.Debris:AddItem(entity, 5)
end

local function SpawnReb()
	local maxRebounds = 3
	local rebarrival = G.LoadGithubAudio(WARN_SND_URL)
	local arrival = Instance.new("Sound")
	if rebarrival then arrival.SoundId = rebarrival end
	arrival.Parent = workspace
	arrival.Volume = 5
	arrival:Play()
	game.Debris:AddItem(arrival, 10)

	local cameraShaker = require(game.ReplicatedStorage.CameraShaker)
	local camera = workspace.CurrentCamera
	local camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
		camera.CFrame = camera.CFrame * cf
	end)

	local Warn = Instance.new("ColorCorrectionEffect", game.Lighting)
	Warn.TintColor = Color3.fromRGB(65, 138, 255)
	Warn.Saturation = -0.7
	Warn.Contrast = 0.2
	game.TweenService:Create(Warn, TweenInfo.new(15), {
		TintColor = Color3.fromRGB(255, 255, 255),
		Saturation = 0,
		Contrast = 0
	}):Play()
	game.Debris:AddItem(Warn, 15)

	camShake:Start()
	camShake:ShakeOnce(10, 3, 0.1, 6, 2, 0.5)
	pcall(Rebound)

	while maxRebounds ~= 0 do
		game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
		task.wait(2)
		pcall(Rebound)
		maxRebounds = maxRebounds - 1
	end

	local AchievementModule = game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.AchievementUnlock
	if AchievementModule == nil then return end
	if workspace:FindFirstChild("ReboundAchievement") then return end
	if not game.ReplicatedStorage:FindFirstChild("ModulesShared") then return end
	local unlockFunc = require(AchievementModule)
	if not workspace:FindFirstChild("ReboundAchievement") then
		unlockFunc(nil, "Rebound")
	end
	local ObtainedBadge = Instance.new("BoolValue")
	ObtainedBadge.Name = "ReboundAchievement"
	ObtainedBadge.Value = true
	ObtainedBadge.Parent = workspace
end

pcall(SpawnReb)

	if getgenv().GrantHardcoreAchievement then
		getgenv().GrantHardcoreAchievement("Rebound")
end
