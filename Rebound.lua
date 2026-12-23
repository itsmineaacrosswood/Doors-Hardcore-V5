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
	local repStorage = game:GetService("ReplicatedStorage")
	local runService = game:GetService("RunService")
	local gameData = repStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	local currentRooms = workspace:WaitForChild("CurrentRooms")
	local killed = false
	local flySpeed = 65
	local heightOffset = Vector3.new(0, 3.5, 0)

	local cameraShaker = require(repStorage:WaitForChild("CameraShaker"))
	local camera = workspace.CurrentCamera
	local camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
		camera.CFrame = camera.CFrame * cf
	end)
	camShake:Start()

	local entity = G.LoadGithubModel and G.LoadGithubModel(MODEL_URL)
	if not entity then return end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
		end
	end
	entity.Parent = workspace

	local entityPart = entity.PrimaryPart or entity:FindFirstChildWhichIsA("BasePart")
	if not entityPart then
		entity:Destroy()
		return
	end

	local minRoom = math.max(1, latestRoom.Value - 7)
	local roomNumbers = {}
	for _, r in ipairs(currentRooms:GetChildren()) do
		local num = tonumber(r.Name)
		if num and not (num < minRoom) and not (num > latestRoom.Value + 1) then
			table.insert(roomNumbers, num)
		end
	end
	table.sort(roomNumbers, function(a, b) return a > b end)

	local waypoints = {}
	for _, num in ipairs(roomNumbers) do
		local room = currentRooms:FindFirstChild(tostring(num))
		if room then
			local exit = room:FindFirstChild("RoomExit")
			local entrance = room:FindFirstChild("RoomEntrance")
			if exit then table.insert(waypoints, exit.CFrame + heightOffset) end
			local nodes = room:FindFirstChild("Nodes")
			local nodeChildren = nodes and nodes:GetChildren() or {}
			if #nodeChildren > 0 then
				for v = #nodeChildren, 1, -1 do
					local n = nodes:FindFirstChild(tostring(v))
					if n then table.insert(waypoints, n.CFrame + heightOffset) end
				end
			end
			if entrance then table.insert(waypoints, entrance.CFrame + heightOffset) end
			if not exit and not entrance and #nodeChildren == 0 then
				table.insert(waypoints, room:GetBoundingBox() + heightOffset)
			end
		end
	end

	if #waypoints == 0 then
		entity:Destroy()
		return
	end

	if entity:IsA("Model") then
		entity:PivotTo(waypoints[1])
	else
		entityPart.CFrame = waypoints[1]
	end

	task.wait(3.5)

	if workspace:FindFirstChild("SeekMovingNewClone") or workspace:FindFirstChild("SeekMoving") then
		entity:Destroy()
		return
	end

	local rebmoving = G.LoadGithubAudio(MOVE_SND_URL)
	local moving = Instance.new("Sound")
	if rebmoving then moving.SoundId = rebmoving end
	moving.Parent = entityPart
	moving.Volume = 10
	moving.Looped = true
	moving:Play()

	local function isBossActive()
		local room = latestRoom.Value
		if room == 50 or room == 100 then return true end
		if workspace:FindFirstChild("SeekMovingNewClone") or workspace:FindFirstChild("SeekMoving") then return true end
		for _, sound in pairs(repStorage:GetChildren()) do
			if sound:IsA("Sound") and sound.IsPlaying and (sound.Name:find("Music") or sound.Name == "Shade") then
				return true
			end
		end
		return false
	end

	local function canSeeTarget(target, size)
		if killed == true or isBossActive() then return false end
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

	local active = true
	task.spawn(function()
		while active and entityPart and entityPart.Parent and entity and entity.Parent do
			task.wait(0.1)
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
							repStorage.GameStats["Player_" .. Plr.Character.Name].Total.DeathCause.Value = "Rebound"
							local hints = {
								"You died to the entity designated as Rebound...",
								"He could trick you by coming through the next doors in the next few seconds!",
								"Whenever this happens, do not go forward, stay on your desired hiding spot!"
							}
							if repStorage:FindFirstChild("RemotesFolder") then
								remotesFolder = repStorage:FindFirstChild("RemotesFolder")
								firesignal(remotesFolder.DeathHint.OnClientEvent, hints, "Blue")
							elseif repStorage:FindFirstChild("Bricks") then
								remotesFolder = repStorage:FindFirstChild("Bricks")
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
					camShake:ShakeOnce(14, 9, 0, 2, 1, 6)
				end
			end
		end
	end)

	for idx = 2, #waypoints do
		if not entity or not entity.Parent or killed then break end
		local targetPos = waypoints[idx].Position
		local startPos = entity:GetPivot().Position
		local duration = math.max((targetPos - startPos).Magnitude / flySpeed, 0.03)
		local elapsed = 0

		while elapsed < duration and entity and entity.Parent and not killed do
			elapsed += runService.Heartbeat:Wait()
			local alpha = math.clamp(elapsed / duration, 0, 1)
			local currentPos = startPos:Lerp(targetPos, alpha)
			local lookCF = CFrame.lookAt(currentPos, targetPos + Vector3.new(0, 0.001, 0))
			local finalCF = CFrame.new(currentPos) * lookCF.Rotation
			if entity:IsA("Model") then
				entity:PivotTo(finalCF)
			else
				entityPart.CFrame = finalCF
			end
		end
	end

	active = false
	moving:Stop()
	entityPart.Anchored = false
	entityPart.CanCollide = false
	game.Debris:AddItem(entity, 5)
end

local function SpawnReb()
	local maxRebounds = 3
	if G.LoadGithubModel then
		local preload = G.LoadGithubModel(MODEL_URL)
		if preload then preload:Destroy() end
	end

	local rebarrival = G.LoadGithubAudio(WARN_SND_URL)
	local arrival = Instance.new("Sound")
	if rebarrival then arrival.SoundId = rebarrival end
	arrival.Parent = workspace
	arrival.Volume = 5
	arrival:Play()
	game.Debris:AddItem(arrival, 8)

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
	task.spawn(function() pcall(Rebound) end)

	while maxRebounds ~= 0 do
		game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
		task.wait(2)
		task.spawn(function() pcall(Rebound) end)
		maxRebounds = maxRebounds - 1
	end

	if getgenv().GrantHardcoreAchievement then
		getgenv().GrantHardcoreAchievement("Rebound")
	end
