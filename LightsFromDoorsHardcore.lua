-- Lights
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentRooms = Workspace:WaitForChild("CurrentRooms")

local GLOW_COLOR = Color3.fromRGB(255, 226, 185)
local WARM_LIGHT_COLOR = Color3.fromRGB(255, 210, 160)
local TOP_HALO_COLOR = Color3.fromRGB(255, 195, 140)
local BEAM_COLOR = Color3.fromRGB(255, 212, 130)

local function isSmallFixture(model)
	if not model:IsA("Model") then return false end
	local name = model.Name:lower()
	if name:find("chandelier") then return false end
	return name:find("lightstand") or name:find("light") or name:find("lamp") or name:find("sconce") or name:find("fixture")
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

local function makeBeamLayer(parent, att0, att1, width, topPoint, midPoint, topAlpha, midAlpha)
	local beam = Instance.new("Beam")
	beam.Name = "LightShaft"
	beam.Attachment0 = att0
	beam.Attachment1 = att1
	beam.Color = ColorSequence.new(BEAM_COLOR)
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.FaceCamera = true
	beam.Segments = 20
	beam.Width0 = width
	beam.Width1 = width
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(topPoint, topAlpha),
		NumberSequenceKeypoint.new(midPoint, midAlpha),
		NumberSequenceKeypoint.new(0.82, midAlpha + (1 - midAlpha) * 0.45),
		NumberSequenceKeypoint.new(1, 1)
	})
	beam.Parent = parent
end

local function createLightShaft(part, fixture)
	local dropLength = getFloorDropDistance(part, fixture)

	local att0 = Instance.new("Attachment")
	att0.Name = "BeamTop"
	att0.Parent = part
	att0.WorldPosition = part.Position + Vector3.new(0, 0.04, 0)

	local att1 = Instance.new("Attachment")
	att1.Name = "BeamBottom"
	att1.Parent = part
	att1.WorldPosition = part.Position + Vector3.new(0, -dropLength, 0)

	if (att1.Position - att0.Position).Magnitude < 0.5 then
		att0.Position = Vector3.new(0, 0.04, 0)
		att1.Position = Vector3.new(0, -dropLength, 0)
	end

	local layers = 22
	local minWidth = 1.5
	local maxWidth = 3.65

	for i = 0, layers - 1 do
		local t = i / (layers - 1)
		local width = minWidth + (maxWidth - minWidth) * t
		local topPoint = 0.02 + (0.22 * (t ^ 1.6))
		local midPoint = math.min(0.68, topPoint + 0.35)
		local topAlpha = 0.905 + (0.092 * (t ^ 0.7))
		local midAlpha = 0.935 + (0.062 * (t ^ 0.7))
		makeBeamLayer(part, att0, att1, width, topPoint, midPoint, topAlpha, midAlpha)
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

	local dust = Instance.new("ParticleEmitter")
	dust.Name = "LightDust"
	dust.Texture = "rbxassetid://243098098"
	dust.Color = ColorSequence.new(Color3.fromRGB(255, 244, 214))
	dust.LightEmission = 1
	dust.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.045),
		NumberSequenceKeypoint.new(0.5, 0.075),
		NumberSequenceKeypoint.new(1, 0.025)
	})
	dust.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.18),
		NumberSequenceKeypoint.new(0.8, 0.25),
		NumberSequenceKeypoint.new(1, 1)
	})
	dust.Lifetime = NumberRange.new(3.0, 5.5)
	dust.Rate = 16
	dust.Speed = NumberRange.new(0.08, 0.25)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Parent = dustHolder
end

local function applyWallLightEffect(fixture)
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
		createLightShaft(bulb, fixture)
	end

	local mainPart = fixtureBase or neonParts[1]

	local haloLight = Instance.new("PointLight")
	haloLight.Name = "SoftWallHalo"
	haloLight.Color = TOP_HALO_COLOR
	haloLight.Brightness = 0.55
	haloLight.Range = 6.5
	haloLight.Shadows = false
	haloLight.Parent = mainPart

	local downHolder = Instance.new("Attachment")
	downHolder.Name = "SoftDownBeam"
	downHolder.Position = Vector3.new(0, -0.2, 0)
	downHolder.Parent = mainPart

	local spot = Instance.new("SpotLight")
	spot.Color = WARM_LIGHT_COLOR
	spot.Brightness = 0.95
	spot.Range = 10.5
	spot.Angle = 72
	spot.Face = Enum.NormalId.Bottom
	spot.Shadows = false
	spot.Parent = downHolder
end

local function scanRoom(room)
	for _, desc in ipairs(room:GetDescendants()) do
		if isSmallFixture(desc) then
			task.defer(applyWallLightEffect, desc)
		end
	end

	room.DescendantAdded:Connect(function(desc)
		if isSmallFixture(desc) then
			task.wait(0.1)
			applyWallLightEffect(desc)
		end
	end)
end

local function syncEarlyRoomsLighting()
	local gameData = ReplicatedStorage:FindFirstChild("GameData")
	local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")

	local origAmbient = Lighting.Ambient
	local origOutdoor = Lighting.OutdoorAmbient
	local origExposure = Lighting.ExposureCompensation
	local origFogEnd = Lighting.FogEnd

	local restored = false

	local function applyEarlyBoost()
		Lighting.Ambient = Color3.fromRGB(115, 95, 78)
		Lighting.OutdoorAmbient = Color3.fromRGB(105, 86, 70)
		Lighting.ExposureCompensation = 0.35
		if Lighting.FogEnd < 180 then
			Lighting.FogEnd = 250
		end
	end

	local function restoreGameLighting()
		if restored then return end
		restored = true
		Lighting.Ambient = origAmbient
		Lighting.OutdoorAmbient = origOutdoor
		Lighting.ExposureCompensation = origExposure
		Lighting.FogEnd = origFogEnd
	end

	task.spawn(function()
		while true do
			local currentNum = latestRoom and latestRoom.Value or 0
			if currentNum >= 2 then
				restoreGameLighting()
				break
			end
			applyEarlyBoost()
			task.wait(0.15)
		end
	end)
end

syncEarlyRoomsLighting()

for _, room in ipairs(CurrentRooms:GetChildren()) do
	scanRoom(room)
end

CurrentRooms.ChildAdded:Connect(function(room)
	task.wait(0.2)
	scanRoom(room)
end)
