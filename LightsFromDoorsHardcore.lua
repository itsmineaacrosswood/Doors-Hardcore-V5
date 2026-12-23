-- Lights
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentRooms = Workspace:WaitForChild("CurrentRooms")

local GLOW_COLOR = Color3.fromRGB(240, 210, 165)
local WARM_LIGHT_COLOR = Color3.fromRGB(250, 210, 155)
local TOP_HALO_COLOR = Color3.fromRGB(245, 195, 140)
local BEAM_COLOR = Color3.fromRGB(250, 215, 135)

local roomConnections = {}
local roomShafts = {}

local function isInsideBigChandelier(inst)
	local curr = inst
	while curr and curr ~= Workspace do
		local n = curr.Name:lower()
		if n:find("chandelier") or n:find("grand") or n:find("lobby") then
			if curr:IsA("Model") then
				local ok, _, size = pcall(function()
					return curr:GetBoundingBox()
				end)
				if not ok or not size or size.X > 4.5 or size.Z > 4.5 or size.Y > 5.0 then
					return true
				end
			else
				return true
			end
		end
		curr = curr.Parent
	end
	return false
end

local function isSmallLightFixture(model)
	if not model:IsA("Model") then return false end
	if isInsideBigChandelier(model) then return false end

	local name = model.Name:lower()
	local isMatch = name:find("lightstand") or name:find("light") or name:find("lamp") or name:find("sconce") or name:find("fixture") or name:find("chandelier")
	if not isMatch then return false end

	local ok, _, size = pcall(function()
		return model:GetBoundingBox()
	end)
	if ok and size and (size.X > 4.5 or size.Z > 4.5 or size.Y > 5.5) then
		return false
	end

	return true
end

local function getFloorDropDistance(part, fixture)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignoreList = {fixture}
	local localPlayer = Players.LocalPlayer
	if localPlayer and localPlayer.Character then
		table.insert(ignoreList, localPlayer.Character)
	end
	params.FilterDescendantsInstances = ignoreList

	local offsets = {
		part.CFrame.LookVector * 0.6,
		-part.CFrame.LookVector * 0.6,
		part.CFrame.RightVector * 0.6,
		-part.CFrame.RightVector * 0.6,
		Vector3.new(0, 0, 0)
	}

	for _, offset in ipairs(offsets) do
		local result = Workspace:Raycast(part.Position + offset, Vector3.new(0, -16, 0), params)
		if result and result.Distance > 2.2 then
			return math.clamp(result.Distance + 0.25, 3.5, 11)
		end
	end

	return 6.8
end

local function trackShaftObj(roomKey, obj)
	if not roomKey then return end
	if not roomShafts[roomKey] then
		roomShafts[roomKey] = {}
	end
	table.insert(roomShafts[roomKey], obj)
end

local function makeBeamLayer(parent, att0, att1, width, topPoint, midPoint, topAlpha, midAlpha, roomKey)
	local beam = Instance.new("Beam")
	beam.Name = "LightShaft"
	beam.Attachment0 = att0
	beam.Attachment1 = att1
	beam.Color = ColorSequence.new(BEAM_COLOR)
	beam.LightEmission = 0.95
	beam.LightInfluence = 0.05
	beam.FaceCamera = true
	beam.Segments = 20
	beam.Width0 = width
	beam.Width1 = width
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(topPoint, topAlpha),
		NumberSequenceKeypoint.new(midPoint, midAlpha),
		NumberSequenceKeypoint.new(0.85, midAlpha + (1 - midAlpha) * 0.45),
		NumberSequenceKeypoint.new(1, 1)
	})
	beam.Parent = parent
	trackShaftObj(roomKey, beam)
end

local function createLightShaft(part, fixture, roomKey)
	local dropLength = getFloorDropDistance(part, fixture)

	local att0 = Instance.new("Attachment")
	att0.Name = "BeamTop"
	att0.Parent = part
	att0.WorldPosition = part.Position + Vector3.new(0, 0.04, 0)
	trackShaftObj(roomKey, att0)

	local att1 = Instance.new("Attachment")
	att1.Name = "BeamBottom"
	att1.Parent = part
	att1.WorldPosition = part.Position + Vector3.new(0, -dropLength, 0)
	trackShaftObj(roomKey, att1)

	if (att1.Position - att0.Position).Magnitude < 0.5 then
		att0.Position = Vector3.new(0, 0.04, 0)
		att1.Position = Vector3.new(0, -dropLength, 0)
	end

	local layers = 22
	local minWidth = 1.5
	local maxWidth = 3.65

	local baseTopAlpha = 0.875
	local spanTopAlpha = 0.115
	local baseMidAlpha = 0.915
	local spanMidAlpha = 0.080

	for i = 0, layers - 1 do
		local t = i / (layers - 1)
		local width = minWidth + (maxWidth - minWidth) * t
		local topPoint = 0.02 + (0.20 * (t ^ 1.6))
		local midPoint = math.min(0.68, topPoint + 0.35)
		local topAlpha = baseTopAlpha + (spanTopAlpha * (t ^ 0.7))
		local midAlpha = baseMidAlpha + (spanMidAlpha * (t ^ 0.7))
		makeBeamLayer(part, att0, att1, width, topPoint, midPoint, topAlpha, midAlpha, roomKey)
	end

	local dustHeight = math.max(2.0, dropLength - 0.3)
	local dustHolder = Instance.new("Part")
	dustHolder.Name = "DustZone"
	dustHolder.Size = Vector3.new(3.0, dustHeight, 1.0)
	dustHolder.CFrame = CFrame.new(part.Position + Vector3.new(0, -(dustHeight * 0.5), 0))
	dustHolder.Anchored = true
	dustHolder.CanCollide = false
	dustHolder.CanTouch = false
	dustHolder.CanQuery = false
	dustHolder.Transparency = 1
	dustHolder.Parent = part
	trackShaftObj(roomKey, dustHolder)

	local dust = Instance.new("ParticleEmitter")
	dust.Name = "LightDust"
	dust.Texture = "rbxassetid://243098098"
	dust.Color = ColorSequence.new(Color3.fromRGB(250, 235, 205))
	dust.LightEmission = 0.85
	dust.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.045),
		NumberSequenceKeypoint.new(0.5, 0.07),
		NumberSequenceKeypoint.new(1, 0.025)
	})
	dust.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.25),
		NumberSequenceKeypoint.new(0.75, 0.35),
		NumberSequenceKeypoint.new(1, 1)
	})
	dust.Lifetime = NumberRange.new(3.0, 5.5)
	dust.Rate = 14
	dust.Speed = NumberRange.new(0.08, 0.22)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Parent = dustHolder
end

local function applyWallLightEffect(fixture, roomKey)
	if not fixture or not fixture.Parent then return end
	if isInsideBigChandelier(fixture) then return end
	if fixture:GetAttribute("CustomWallGlow") then return end
	fixture:SetAttribute("CustomWallGlow", true)

	local neonParts = {}
	local fixtureBase = fixture:FindFirstChild("LightFixture", true)

	for _, obj in ipairs(fixture:GetDescendants()) do
		if obj:IsA("BasePart") then
			local pName = obj.Name:lower()
			if obj.Material == Enum.Material.Neon or pName == "neon" or pName:find("bulb") or pName:find("glass") or pName:find("shade") then
				obj.Material = Enum.Material.Neon
				obj.Color = GLOW_COLOR
				obj.CastShadow = false
				table.insert(neonParts, obj)
			end
		elseif obj:IsA("Light") or obj:IsA("SurfaceGui") or obj:IsA("BillboardGui") then
			obj.Enabled = false
		elseif obj:IsA("Beam") or obj:IsA("ParticleEmitter") then
			obj.Enabled = false
		end
	end

	if #neonParts == 0 then return end

	for _, bulb in ipairs(neonParts) do
		createLightShaft(bulb, fixture, roomKey)
	end

	local mainPart = fixtureBase or neonParts[1]

	local haloLight = Instance.new("PointLight")
	haloLight.Name = "SoftWallHalo"
	haloLight.Color = TOP_HALO_COLOR
	haloLight.Brightness = 0.45
	haloLight.Range = 6.0
	haloLight.Shadows = false
	haloLight.Parent = mainPart
	trackShaftObj(roomKey, haloLight)

	local downHolder = Instance.new("Attachment")
	downHolder.Name = "SoftDownBeam"
	downHolder.Position = Vector3.new(0, -0.2, 0)
	downHolder.Parent = mainPart
	trackShaftObj(roomKey, downHolder)

	local spot = Instance.new("SpotLight")
	spot.Color = WARM_LIGHT_COLOR
	spot.Brightness = 0.75
	spot.Range = 10.0
	spot.Angle = 70
	spot.Face = Enum.NormalId.Bottom
	spot.Shadows = false
	spot.Parent = downHolder
end

local function cleanupOldRooms(currentRoomNum)
	for roomKey, objs in pairs(roomShafts) do
		local rNum = tonumber(roomKey)
		if rNum and (currentRoomNum - rNum) >= 3 then
			for _, obj in ipairs(objs) do
				if obj and obj.Parent then
					obj:Destroy()
				end
			end
			roomShafts[roomKey] = nil
			if roomConnections[roomKey] then
				roomConnections[roomKey]:Disconnect()
				roomConnections[roomKey] = nil
			end
		end
	end
end

local function scanRoom(room)
	local roomKey = room.Name
	for _, desc in ipairs(room:GetDescendants()) do
		if isSmallLightFixture(desc) then
			task.defer(applyWallLightEffect, desc, roomKey)
		end
	end

	if roomConnections[roomKey] then
		roomConnections[roomKey]:Disconnect()
	end
	roomConnections[roomKey] = room.DescendantAdded:Connect(function(desc)
		if isSmallLightFixture(desc) then
			task.wait(0.1)
			applyWallLightEffect(desc, roomKey)
		end
	end)
end

for _, room in ipairs(CurrentRooms:GetChildren()) do
	scanRoom(room)
end

CurrentRooms.ChildAdded:Connect(function(room)
	task.wait(0.2)
	scanRoom(room)
	local num = tonumber(room.Name)
	if num then
		cleanupOldRooms(num)
	end
end)

local gameData = ReplicatedStorage:FindFirstChild("GameData")
local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
if latestRoom then
	latestRoom.Changed:Connect(function(val)
		cleanupOldRooms(val)
	end)
end
