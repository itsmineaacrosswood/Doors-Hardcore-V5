-- Lights
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentRooms = Workspace:WaitForChild("CurrentRooms")

local GLOW_COLOR = Color3.fromRGB(255, 206, 130)
local BEAM_COLOR = Color3.fromRGB(255, 198, 105)
local SPOT_COLOR = Color3.fromRGB(255, 185, 115)
local POINT_COLOR = Color3.fromRGB(255, 190, 125)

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
	local name = model.Name:lower()
	if name == "light_fixtures" or name == "assets" then return false end
	if isInsideBigChandelier(model) then return false end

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

local function isColorBroken(col)
	return col.R < 0.15 and col.G < 0.15 and col.B < 0.15
end

local function isFixtureWorking(fixture, targetNeon)
	if not fixture or not fixture.Parent or not targetNeon or not targetNeon.Parent then
		return false
	end
	if not (targetNeon.Transparency < 0.5) then
		return false
	end
	if isColorBroken(targetNeon.Color) then
		return false
	end
	return true
end

local function trackShaftObj(roomKey, obj)
	if not roomKey then return end
	if not roomShafts[roomKey] then
		roomShafts[roomKey] = {}
	end
	table.insert(roomShafts[roomKey], obj)
end

local function buildExactHardcoreLight(neonPart, fixture, roomKey)
	local attTop = Instance.new("Attachment")
	attTop.Name = "atachm"
	attTop.Parent = neonPart
	attTop.WorldPosition = neonPart.Position + Vector3.new(0, 2.25, 0)
	trackShaftObj(roomKey, attTop)

	local attBottom = Instance.new("Attachment")
	attBottom.Name = "King attachment the second"
	attBottom.Parent = neonPart
	attBottom.WorldPosition = neonPart.Position + Vector3.new(0, -10.5, 0)
	trackShaftObj(roomKey, attBottom)

	local mainBeam = Instance.new("Beam")
	mainBeam.Name = "HardcoreMainBeam"
	mainBeam.Attachment0 = attBottom
	mainBeam.Attachment1 = attTop
	mainBeam.Texture = "rbxassetid://867619398"
	mainBeam.TextureMode = Enum.TextureMode.Stretch
	mainBeam.TextureSpeed = 0
	mainBeam.Color = ColorSequence.new(BEAM_COLOR)
	mainBeam.LightEmission = 1
	mainBeam.LightInfluence = 0
	mainBeam.FaceCamera = true
	mainBeam.Segments = 14
	mainBeam.Width0 = 5.8
	mainBeam.Width1 = 3.0
	mainBeam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.85),
		NumberSequenceKeypoint.new(0.62, 0.56),
		NumberSequenceKeypoint.new(0.80, 0.40),
		NumberSequenceKeypoint.new(1, 0.58)
	})
	mainBeam.Parent = neonPart
	trackShaftObj(roomKey, mainBeam)

	local haloAtt = Instance.new("Attachment")
	haloAtt.Name = "Bright sh idfk"
	haloAtt.Parent = neonPart
	haloAtt.WorldPosition = neonPart.Position + Vector3.new(0, 0.12, 0)
	trackShaftObj(roomKey, haloAtt)

	local haloParticle = Instance.new("ParticleEmitter")
	haloParticle.Texture = "rbxassetid://134531489"
	haloParticle.Color = ColorSequence.new(BEAM_COLOR)
	haloParticle.LightEmission = 0.85
	haloParticle.Rate = 20
	haloParticle.Speed = NumberRange.new(0, 0)
	haloParticle.Lifetime = NumberRange.new(0.5, 0.5)
	haloParticle.LockedToPart = true
	haloParticle.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.35),
		NumberSequenceKeypoint.new(0.5, 1.70),
		NumberSequenceKeypoint.new(1, 1.35)
	})
	haloParticle.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.68),
		NumberSequenceKeypoint.new(0.48, 0.75),
		NumberSequenceKeypoint.new(1, 1)
	})
	haloParticle.Parent = haloAtt

	local centerAtt = Instance.new("Attachment")
	centerAtt.Name = "CenterAttach"
	centerAtt.Parent = neonPart
	centerAtt.WorldPosition = neonPart.Position + Vector3.new(0, -0.54, 0)
	trackShaftObj(roomKey, centerAtt)

	local spot = Instance.new("SpotLight")
	spot.Name = "HardcoreCustomSpot"
	spot.Color = SPOT_COLOR
	spot.Brightness = 0.35
	spot.Range = 36
	spot.Angle = 90
	spot.Face = Enum.NormalId.Bottom
	spot.Shadows = false
	spot.Parent = centerAtt

	local pLight = Instance.new("PointLight")
	pLight.Name = "HardcoreCustomPoint"
	pLight.Color = POINT_COLOR
	pLight.Brightness = 0.15
	pLight.Range = 20
	pLight.Shadows = false
	pLight.Parent = centerAtt

	local dustPart = Instance.new("Part")
	dustPart.Name = "Dust"
	dustPart.Size = Vector3.new(3.2, 9.5, 2.0)
	dustPart.CFrame = CFrame.new(neonPart.Position + Vector3.new(0, -4.5, 0))
	dustPart.Anchored = true
	dustPart.CanCollide = false
	dustPart.CanTouch = false
	dustPart.CanQuery = false
	dustPart.Transparency = 1
	dustPart.Parent = fixture
	trackShaftObj(roomKey, dustPart)

	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxassetid://173642823"
	dust.Color = ColorSequence.new(BEAM_COLOR)
	dust.LightEmission = 1
	dust.Rate = 0.6
	dust.Speed = NumberRange.new(0, 0)
	dust.Lifetime = NumberRange.new(5, 5)
	dust.Size = NumberSequence.new(4.5)
	dust.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.05, 0),
		NumberSequenceKeypoint.new(0.93, 0),
		NumberSequenceKeypoint.new(1, 1)
	})
	dust.Parent = dustPart

	local function setShaftVisible(state)
		if mainBeam and mainBeam.Parent then mainBeam.Enabled = state end
		if haloParticle and haloParticle.Parent then haloParticle.Enabled = state end
		if spot and spot.Parent then spot.Enabled = state end
		if pLight and pLight.Parent then pLight.Enabled = state end
		if dust and dust.Parent then dust.Enabled = state end
	end

	local function refreshState()
		if not neonPart or not neonPart.Parent or not fixture or not fixture.Parent then
			setShaftVisible(false)
			return
		end
		local alive = isFixtureWorking(fixture, neonPart) and (neonPart.Material == Enum.Material.Neon)
		setShaftVisible(alive)
	end

	local syncingColor = false
	local function syncAllColors(newCol)
		if syncingColor then return end
		if isColorBroken(newCol) then
			setShaftVisible(false)
			return
		end
		syncingColor = true
		if neonPart and neonPart.Parent and neonPart.Color ~= newCol then
			neonPart.Color = newCol
		end
		if mainBeam and mainBeam.Parent then
			mainBeam.Color = ColorSequence.new(newCol)
		end
		if haloParticle and haloParticle.Parent then
			haloParticle.Color = ColorSequence.new(newCol)
		end
		if spot and spot.Parent then
			spot.Color = newCol
		end
		if pLight and pLight.Parent then
			pLight.Color = newCol
		end
		if dust and dust.Parent then
			dust.Color = ColorSequence.new(newCol)
		end
		syncingColor = false
		refreshState()
	end

	neonPart:GetPropertyChangedSignal("Material"):Connect(refreshState)
	neonPart:GetPropertyChangedSignal("Transparency"):Connect(refreshState)
	neonPart:GetPropertyChangedSignal("Color"):Connect(function()
		syncAllColors(neonPart.Color)
	end)

	local fixturePart = fixture:FindFirstChild("LightFixture", true)
	if fixturePart and fixturePart:IsA("BasePart") then
		fixturePart:GetPropertyChangedSignal("Color"):Connect(function()
			syncAllColors(fixturePart.Color)
		end)
	end

	for _, obj in ipairs(fixture:GetDescendants()) do
		if obj:IsA("Light") and obj.Name ~= "HardcoreCustomSpot" and obj.Name ~= "HardcoreCustomPoint" then
			obj:GetPropertyChangedSignal("Color"):Connect(function()
				syncAllColors(obj.Color)
			end)
			obj:GetPropertyChangedSignal("Enabled"):Connect(refreshState)
		end
	end
end

local function applyHardcoreFixture(fixture, roomKey)
	if not fixture or not fixture.Parent then return end
	if fixture.Name:lower() == "light_fixtures" then return end
	if isInsideBigChandelier(fixture) then return end
	if fixture:GetAttribute("CustomWallGlow") then return end

	local room = fixture:FindFirstAncestorOfClass("Model")
	while room and room.Parent ~= CurrentRooms do
		room = room.Parent
	end
	if room and (room:GetAttribute("DarkRoom") or room:GetAttribute("IsDark")) then
		return
	end

	local targetNeon = fixture:FindFirstChild("Neon", true)
	if not (targetNeon and targetNeon:IsA("BasePart")) then
		for _, obj in ipairs(fixture:GetDescendants()) do
			if obj:IsA("BasePart") then
				local pName = obj.Name:lower()
				if obj.Material == Enum.Material.Neon or pName:find("bulb") or pName:find("glass") then
					targetNeon = obj
					break
				end
			end
		end
	end

	if not targetNeon then return end
	if not isFixtureWorking(fixture, targetNeon) then return end

	fixture:SetAttribute("CustomWallGlow", true)

	local initialColor = GLOW_COLOR
	local origLight = fixture:FindFirstChildWhichIsA("Light", true)
	if origLight and origLight.Color ~= Color3.new(1, 1, 1) and not isColorBroken(origLight.Color) then
		initialColor = origLight.Color
	elseif targetNeon.Color ~= Color3.new(1, 1, 1) and not isColorBroken(targetNeon.Color) then
		initialColor = targetNeon.Color
	end

	targetNeon.Material = Enum.Material.Neon
	targetNeon.Color = initialColor
	targetNeon.CastShadow = false

	for _, obj in ipairs(fixture:GetDescendants()) do
		if obj:IsA("Beam") or obj:IsA("ParticleEmitter") then
			obj.Enabled = false
		end
	end

	buildExactHardcoreLight(targetNeon, fixture, roomKey)
	if initialColor ~= GLOW_COLOR then
		targetNeon.Color = initialColor
	end
end

local function cleanupOldRooms(currentRoomNum)
	for roomKey, objs in pairs(roomShafts) do
		local rNum = tonumber(roomKey)
		if rNum and not (currentRoomNum - rNum < 6) then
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
	if room:GetAttribute("DarkRoom") or room:GetAttribute("IsDark") then return end
	local roomKey = room.Name
	for _, desc in ipairs(room:GetDescendants()) do
		if isSmallLightFixture(desc) then
			task.delay(0.15, applyHardcoreFixture, desc, roomKey)
		end
	end

	if roomConnections[roomKey] then
		roomConnections[roomKey]:Disconnect()
	end
	roomConnections[roomKey] = room.DescendantAdded:Connect(function(desc)
		if isSmallLightFixture(desc) then
			task.wait(0.2)
			applyHardcoreFixture(desc, roomKey)
		end
	end)
end

for _, room in ipairs(CurrentRooms:GetChildren()) do
	scanRoom(room)
end

CurrentRooms.ChildAdded:Connect(function(room)
	task.wait(0.25)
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
