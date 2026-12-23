-- Christmas Update!
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")

local SEEK_EYE_IMAGE_ID = "rbxassetid://105004021255195"
local CHRISTMAS_MUSIC_ID = "rbxassetid://1841342574"
local MUSIC_VOLUME = 0.08

local MIN_ROOM_SIZE = 36
local EARLY_RANGE = {12, 30}
local MAX_EARLY_SPAWNS = 3

local earlySpawnsCount = 0
local activeTrees = {}

local CHRISTMAS_PALETTE = {
	Color3.fromRGB(185, 35, 35),
	Color3.fromRGB(28, 125, 55),
	Color3.fromRGB(235, 240, 245),
	Color3.fromRGB(218, 175, 55)
}

local function applyDarkSettings()
	local gameData = ReplicatedStorage:FindFirstChild("GameData")
	local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
	if latestRoom and latestRoom.Value >= 50 then return end

	Lighting.Ambient = Color3.fromRGB(6, 6, 8)
	Lighting.OutdoorAmbient = Color3.fromRGB(4, 4, 6)
	Lighting.Brightness = 0.15
	Lighting.ExposureCompensation = -0.35
	Lighting.FogColor = Color3.fromRGB(4, 4, 6)
	Lighting.FogStart = 5
	if Lighting.FogEnd > 55 or Lighting.FogEnd == 0 then
		Lighting.FogEnd = 55
	end
end

local function enableDarkRooms()
	applyDarkSettings()
	local gameData = ReplicatedStorage:FindFirstChild("GameData")
	local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
	if latestRoom then
		latestRoom.Changed:Connect(function()
			task.delay(0.1, applyDarkSettings)
		end)
	end
end

local function playChristmasMusic()
	pcall(function()
		local old = SoundService:FindFirstChild("CustomChristmasMusic")
		if old then old:Destroy() end

		local sound = Instance.new("Sound")
		sound.Name = "CustomChristmasMusic"
		sound.SoundId = CHRISTMAS_MUSIC_ID
		sound.Volume = MUSIC_VOLUME
		sound.Looped = true
		sound.Parent = SoundService
		sound:Play()
	end)
end

local function styleSeekEyeFast(eyeObj)
	if not eyeObj or eyeObj:GetAttribute("EyeStyled") then return end
	eyeObj:SetAttribute("EyeStyled", true)
	local parts = eyeObj:IsA("BasePart") and {eyeObj} or eyeObj:GetChildren()
	for _, p in ipairs(parts) do
		if p:IsA("BasePart") then
			p:SetAttribute("ChristmasStyled", true)
			p.Color = Color3.fromRGB(220, 35, 35)
			p.Material = Enum.Material.Neon
			for _, d in ipairs(p:GetChildren()) do
				if d:IsA("Decal") or d:IsA("Texture") then
					d.Texture = SEEK_EYE_IMAGE_ID
				end
			end
		end
	end
end

local function stylePart(part, index)
	if not part:IsA("BasePart") then return end
	if part:GetAttribute("ChristmasStyled") then return end
	if part.Transparency >= 0.95 then return end

	local n = string.lower(part.Name)
	local p = part.Parent and string.lower(part.Parent.Name) or ""

	if n == "eye" or p == "eye" then
		styleSeekEyeFast(p == "eye" and part.Parent or part)
		return
	end

	if string.find(n, "hitbox") or string.find(n, "collision") or string.find(n, "trigger") then
		return
	end

	part:SetAttribute("ChristmasStyled", true)

	if string.find(n, "wall") or string.find(p, "wall") or string.find(n, "pillar") then
		part.Material = Enum.Material.SmoothPlastic
		part.Color = Color3.fromRGB(228, 234, 242)
	elseif string.find(n, "floor") or string.find(p, "floor") or string.find(n, "rug") then
		part.Color = Color3.fromRGB(145, 25, 30)
		part.Material = Enum.Material.Fabric
	else
		local col = CHRISTMAS_PALETTE[(index % #CHRISTMAS_PALETTE) + 1]
		part.Color = part.Color:Lerp(col, 0.65)
	end
end

local function cleanupOldTrees(currentRoomNum)
	for roomNum, tree in pairs(activeTrees) do
		if currentRoomNum - roomNum >= 2 then
			if tree and tree.Parent then
				tree:Destroy()
			end
			activeTrees[roomNum] = nil
		end
	end
end

local function spawnChristmasTree(room, groundPos, roomNum)
	local treeModel = Instance.new("Model")
	treeModel.Name = "CustomChristmasTree"
	treeModel.Parent = room
	activeTrees[roomNum] = treeModel

	local trunk = Instance.new("Part")
	trunk.Name = "Trunk"
	trunk.Size = Vector3.new(2.4, 5, 2.4)
	trunk.Position = groundPos + Vector3.new(0, 2.5, 0)
	trunk.Anchored = true
	trunk.CanCollide = true
	trunk.Material = Enum.Material.Wood
	trunk.Color = Color3.fromRGB(92, 58, 33)
	trunk.Parent = treeModel

	local tiers = {
		{y = 6.2, size = Vector3.new(11, 3.2, 11)},
		{y = 9.0, size = Vector3.new(8.8, 3.0, 8.8)},
		{y = 11.6, size = Vector3.new(6.6, 2.8, 6.6)},
		{y = 14.0, size = Vector3.new(4.4, 2.5, 4.4)},
		{y = 16.0, size = Vector3.new(2.4, 2.2, 2.4)}
	}

	local ornamentColors = {
		Color3.fromRGB(235, 40, 40),
		Color3.fromRGB(250, 210, 50),
		Color3.fromRGB(60, 160, 255),
		Color3.fromRGB(255, 255, 255)
	}

	for tierIdx, data in ipairs(tiers) do
		local leaves = Instance.new("Part")
		leaves.Name = "Leaves_" .. tostring(tierIdx)
		leaves.Size = data.size
		leaves.Position = groundPos + Vector3.new(0, data.y, 0)
		leaves.Orientation = Vector3.new(0, tierIdx * 22, 0)
		leaves.Anchored = true
		leaves.CanCollide = false
		leaves.Material = Enum.Material.Grass
		leaves.Color = Color3.fromRGB(24, 108, 42)
		leaves.Parent = treeModel

		local hx = data.size.X * 0.48
		local hz = data.size.Z * 0.48
		local corners = {
			Vector3.new(hx, -0.5, hz),
			Vector3.new(-hx, -0.5, hz),
			Vector3.new(hx, -0.5, -hz),
			Vector3.new(-hx, -0.5, -hz)
		}

		for cIdx, offset in ipairs(corners) do
			local ball = Instance.new("Part")
			ball.Shape = Enum.PartType.Ball
			ball.Size = Vector3.new(0.85, 0.85, 0.85)
			ball.Position = leaves.Position + offset
			ball.Anchored = true
			ball.CanCollide = false
			ball.Material = Enum.Material.Neon
			local colorIdx = ((tierIdx + cIdx) % #ornamentColors) + 1
			ball.Color = ornamentColors[colorIdx]
			ball.Parent = treeModel
		end
	end

	local star = Instance.new("Part")
	star.Name = "TreeStar"
	star.Size = Vector3.new(1.8, 1.8, 1.8)
	star.Position = groundPos + Vector3.new(0, 17.8, 0)
	star.Orientation = Vector3.new(0, 45, 45)
	star.Anchored = true
	star.CanCollide = false
	star.Material = Enum.Material.Neon
	star.Color = Color3.fromRGB(255, 225, 75)
	star.Parent = treeModel

	local treeLight = Instance.new("PointLight")
	treeLight.Brightness = 1.4
	treeLight.Range = 22
	treeLight.Color = Color3.fromRGB(255, 225, 165)
	treeLight.Parent = star
end

local function findSafeCenterInsideRoom(room)
	local floorParts = {}
	for _, obj in ipairs(room:GetDescendants()) do
		if obj:IsA("BasePart") and obj.CanCollide and obj.Transparency < 1 then
			local n = string.lower(obj.Name)
			local p = obj.Parent and string.lower(obj.Parent.Name) or ""
			if string.find(n, "floor") or string.find(p, "floor") then
				table.insert(floorParts, obj)
			end
		end
	end

	if #floorParts == 0 then return nil end

	local minX, minY, minZ = math.huge, math.huge, math.huge
	local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge

	for _, fp in ipairs(floorParts) do
		local pos = fp.Position
		local half = fp.Size * 0.5
		minX = math.min(minX, pos.X - half.X)
		maxX = math.max(maxX, pos.X + half.X)
		minY = math.min(minY, pos.Y - half.Y)
		maxY = math.max(maxY, pos.Y + half.Y)
		minZ = math.min(minZ, pos.Z - half.Z)
		maxZ = math.max(maxZ, pos.Z + half.Z)
	end

	if (maxX - minX) < MIN_ROOM_SIZE or (maxZ - minZ) < MIN_ROOM_SIZE then
		return nil
	end

	local cx = (minX + maxX) * 0.5
	local cz = (minZ + maxZ) * 0.5
	local center = Vector3.new(cx, maxY + 4, cz)

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances = {room}

	local down = Workspace:Raycast(center, Vector3.new(0, -15, 0), rayParams)
	if not down then return nil end

	local groundPoint = down.Position
	local checkOrigin = groundPoint + Vector3.new(0, 3, 0)
	local directions = {
		Vector3.new(10, 0, 0),
		Vector3.new(-10, 0, 0),
		Vector3.new(0, 0, 10),
		Vector3.new(0, 0, -10)
	}

	for _, dir in ipairs(directions) do
		if Workspace:Raycast(checkOrigin, dir, rayParams) then
			return nil
		end
	end

	return groundPoint
end

local function processRoom(room)
	if not room or room:GetAttribute("ChristmasRoomProcessed") then return end
	room:SetAttribute("ChristmasRoomProcessed", true)
	task.wait(0.25)

	pcall(function()
		local roomNum = tonumber(room.Name)
		if roomNum then
			cleanupOldTrees(roomNum)
		end

		if roomNum and roomNum >= 50 then return end

		local descendants = room:GetDescendants()
		for i, obj in ipairs(descendants) do
			stylePart(obj, i)
			if i % 40 == 0 then
				task.wait()
			end
		end

		if not roomNum then return end

		local inEarly = roomNum >= EARLY_RANGE[1] and roomNum <= EARLY_RANGE[2]
		local canEarly = inEarly and (earlySpawnsCount < MAX_EARLY_SPAWNS)
		if not canEarly then return end

		local safeGround = findSafeCenterInsideRoom(room)
		if safeGround and math.random(1, 100) <= 65 then
			spawnChristmasTree(room, safeGround, roomNum)
			earlySpawnsCount += 1
		end
	end)
end

enableDarkRooms()
playChristmasMusic()

local currentRooms = Workspace:WaitForChild("CurrentRooms")
for _, room in ipairs(currentRooms:GetChildren()) do
	task.spawn(processRoom, room)
end

currentRooms.ChildAdded:Connect(function(newRoom)
	task.spawn(processRoom, newRoom)
end)
