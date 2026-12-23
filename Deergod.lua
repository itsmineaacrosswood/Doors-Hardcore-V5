-- DeerGod (V5)
local G = getgenv()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local CHASE_SND_URL = "https://" .. ghHost .. "/Francisco1692qzd/Doors-Hotel-Hardcore/refs/heads/main/DeerGodChaseTheme.mp3"

G.LoadGithubAudio = function(url)
	if not (writefile and getcustomasset and request) then return nil end

	local function generateFileName(u)
		local hash = 0
		for i = 1, #u do
			hash = (hash * 31 + string.byte(u, i)) % 2^32
		end
		return "deergodchase_" .. tostring(hash) .. ".mp3"
	end

	local fileName = generateFileName(url)
	local success, exists = pcall(function() return isfile and isfile(fileName) end)

	if success and exists then
		local ok, assetId = pcall(getcustomasset, fileName)
		if ok and assetId then return assetId end
	end

	local okReq, response = pcall(request, {
		Url = url,
		Method = "GET"
	})
	if not okReq or not response or response.StatusCode ~= 200 or not response.Body or #response.Body < 500 then
		return nil
	end

	pcall(writefile, fileName, response.Body)
	local ok, assetId = pcall(getcustomasset, fileName)
	return ok and assetId or nil
end

local function DeerGod()
	local flySpeed = 15
	local heightOffset = Vector3.new(0, 2, 0)
	local gameData = ReplicatedStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	local currentRooms = workspace:WaitForChild("CurrentRooms")
	local player = Players.LocalPlayer

	local startRoomNumber = latestRoom.Value
	if startRoomNumber == 0 or startRoomNumber == 50 or startRoomNumber == 100 then return end

	local startRoom = currentRooms:FindFirstChild(tostring(startRoomNumber))

	local okObj, objects = pcall(function() return game:GetObjects("rbxassetid://12262883448") end)
	local entity = okObj and objects and objects[1]
	if not entity then return end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
		end
	end
	entity.Parent = workspace

	local entityPart = entity:FindFirstChildWhichIsA("BasePart")
	if not entityPart then entity:Destroy() return end

	local chaseTheme = G.LoadGithubAudio(CHASE_SND_URL)
	local chaseMusic = Instance.new("Sound", workspace)
	chaseMusic.SoundId = chaseTheme or "rbxassetid://1843404009"
	chaseMusic.Volume = 3
	chaseMusic.Looped = true
	chaseMusic:Play()

	local camShake, cameraShaker
	local okShake, mod = pcall(function() return require(ReplicatedStorage:WaitForChild("CameraShaker")) end)
	if okShake and mod then
		cameraShaker = mod
		local camera = workspace.CurrentCamera
		camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf) camera.CFrame = camera.CFrame * cf end)
		camShake:Start()
	end

	local minRoom = math.max(1, latestRoom.Value - 7)
	local waypoints, roomNumbers = {}, {}
	local targetRooms = {}

	for _, r in ipairs(currentRooms:GetChildren()) do
		local num = tonumber(r.Name)
		if num and not (num < minRoom) and not (num > latestRoom.Value + 1) then
			table.insert(roomNumbers, num)
		end
	end
	table.sort(roomNumbers)

	for _, num in ipairs(roomNumbers) do
		local room = currentRooms:FindFirstChild(tostring(num))
		if room then
			table.insert(targetRooms, room)
			local nodes = room:FindFirstChild("Nodes")
			local nodeChildren = nodes and nodes:GetChildren() or {}
			if #nodeChildren > 0 then
				for v = 1, #nodeChildren do
					local n = nodes:FindFirstChild(tostring(v))
					if n then table.insert(waypoints, n.CFrame + heightOffset) end
				end
			else
				local entrance = room:FindFirstChild("RoomEntrance")
				local exit = room:FindFirstChild("RoomExit")
				if entrance then table.insert(waypoints, entrance.CFrame + heightOffset) end
				if exit then table.insert(waypoints, exit.CFrame + heightOffset) end
				if not entrance and not exit then table.insert(waypoints, room:GetBoundingBox() + heightOffset) end
			end
		end
	end

	local breakableLights = {}
	for _, room in ipairs(targetRooms) do
		for _, obj in ipairs(room:GetDescendants()) do
			if obj:IsA("Light") or obj:IsA("Beam") or obj:IsA("ParticleEmitter") or obj:IsA("SurfaceGui") or obj:IsA("BillboardGui") then
				local parentPart = obj:FindFirstAncestorWhichIsA("BasePart")
				if parentPart then
					table.insert(breakableLights, {inst = obj, part = parentPart, kind = "toggle", broken = false})
				end
			elseif obj:IsA("BasePart") and (obj.Material == Enum.Material.Neon or obj.Name:lower():find("bulb") or obj.Name:lower():find("neon")) then
				table.insert(breakableLights, {inst = obj, part = obj, kind = "part", broken = false})
			end
		end
	end

	if startRoom then
		task.spawn(function()
			while startRoom and startRoom.Parent do
				local anyAlive = false
				for _, item in ipairs(breakableLights) do
					if not item.broken and item.inst and item.inst.Parent and item.inst:IsDescendantOf(startRoom) then
						anyAlive = true
						if item.kind == "toggle" and item.inst:IsA("Light") and math.random(1, 2) == 1 then
							item.inst.Enabled = not item.inst.Enabled
						elseif item.kind == "part" and math.random(1, 2) == 1 then
							item.inst.Material = (item.inst.Material == Enum.Material.Neon) and Enum.Material.SmoothPlastic or Enum.Material.Neon
						end
					end
				end
				if not anyAlive then break end
				task.wait(0.1)
			end
		end)
	end

	if #waypoints > 0 then
		if entity:IsA("Model") then entity:PivotTo(waypoints[1]) else entityPart.CFrame = waypoints[1] end
	end

	local killed, active = false, true
	local lastShatterSound = 0

	local function smashNearbyLights()
		local pos = entityPart.Position
		local didSmash = false
		for _, item in ipairs(breakableLights) do
			if not item.broken and item.part and item.part.Parent then
				if not ((item.part.Position - pos).Magnitude > 22) then
					item.broken = true
					didSmash = true
					if item.kind == "toggle" then
						if item.inst and item.inst.Parent then
							item.inst.Enabled = false
						end
					elseif item.kind == "part" then
						if item.inst and item.inst.Parent then
							item.inst.Material = Enum.Material.SmoothPlastic
							item.inst.Color = Color3.fromRGB(35, 35, 40)
						end
					end
				end
			end
		end

		if didSmash and (tick() - lastShatterSound) > 0.35 then
			lastShatterSound = tick()
			local shatter = Instance.new("Sound")
			shatter.SoundId = "rbxassetid://9114221580"
			shatter.Volume = 1.6
			shatter.PlaybackSpeed = math.random(90, 115) / 100
			shatter.Parent = entityPart
			shatter:Play()
			game:GetService("Debris"):AddItem(shatter, 2)
		end
	end

	local function canSeeTarget(target, range)
		if killed then return false end
		local hrp = target:FindFirstChild("HumanoidRootPart")
		if not hrp then return false end
		local origin = entityPart.Position
		local diff = hrp.Position - origin
		if diff.Magnitude > range then return false end
		local rayParams = RaycastParams.new()
		rayParams.FilterDescendantsInstances = {entity}
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		local result = workspace:Raycast(origin, diff.Unit * range, rayParams)
		if result and result.Instance and result.Instance:IsDescendantOf(target) then
			killed = true
			return true
		end
		return false
	end

	task.wait(1)
	task.spawn(function()
		while active and entity and entity.Parent do
			task.wait(0.08)
			smashNearbyLights()
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if char and hum and hum.Health > 0 and canSeeTarget(char, 50) and not char:GetAttribute("Hiding") then
				hum:TakeDamage(100)
				pcall(function()
					ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Deer God"
					local hints = {"You died to Dear god...", "Hide wont work, so try running", "Avoid eye contact!"}
					local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
					if rem then firesignal(rem.DeathHint.OnClientEvent, hints, "Blue") end
				end)
			end
		end
	end)

	task.spawn(function()
		while active and entity and entity.Parent do
			task.wait(1.6)
			if active and camShake and cameraShaker then camShake:Shake(cameraShaker.Presets.Earthquake) end
		end
	end)

	local startTime = tick()
	for idx = 2, #waypoints do
		if not entity or not entity.Parent then break end
		local targetPos = waypoints[idx].Position
		local startPos = entity:GetPivot().Position
		local duration = math.max((targetPos - startPos).Magnitude / flySpeed, 0.05)
		local elapsed = 0
		while elapsed < duration and entity and entity.Parent do
			elapsed += RunService.Heartbeat:Wait()
			local alpha = math.clamp(elapsed / duration, 0, 1)
			local currentPos = startPos:Lerp(targetPos, alpha)
			local hoverY = math.sin((tick() - startTime) * 3.5) * 0.65
			local lookCF = CFrame.lookAt(currentPos, targetPos + Vector3.new(0, 0.001, 0))
			local finalCF = CFrame.new(currentPos + Vector3.new(0, hoverY, 0)) * lookCF.Rotation
			if entity:IsA("Model") then entity:PivotTo(finalCF) else entityPart.CFrame = finalCF end
		end
	end

	active = false
	if getgenv().GrantHardcoreAchievement then
		getgenv().GrantHardcoreAchievement("DeerGod")
	end

	local sinkStart = entity and entity.Parent and entity:GetPivot()
	local sinkTime = 0
	while sinkStart and sinkTime < 1.5 and entity and entity.Parent do
		sinkTime += RunService.Heartbeat:Wait()
		local sinkCF = sinkStart * CFrame.new(0, -80 * math.clamp(sinkTime / 1.5, 0, 1), 0)
		if entity:IsA("Model") then entity:PivotTo(sinkCF) else entityPart.CFrame = sinkCF end
	end

	if entity then entity:Destroy() end
	if chaseMusic then chaseMusic:Destroy() end
end

task.spawn(DeerGod)
