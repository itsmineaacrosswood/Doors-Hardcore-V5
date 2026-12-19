-- Lights
local Workspace = game:GetService("Workspace")
local CurrentRooms = Workspace:WaitForChild("CurrentRooms")

local GLOW_COLOR = Color3.fromRGB(255, 224, 185)
local WARM_LIGHT_COLOR = Color3.fromRGB(255, 200, 140)
local TOP_HALO_COLOR = Color3.fromRGB(255, 165, 105)

local function isSmallFixture(model)
	if not model:IsA("Model") then return false end
	local name = model.Name:lower()
	if name:find("chandelier") then return false end
	return name:find("light") or name:find("lamp") or name:find("sconce") or name:find("fixture")
end

local function applyWallLightEffect(fixture)
	if fixture:GetAttribute("CustomWallGlow") then return end
	fixture:SetAttribute("CustomWallGlow", true)

	local neonParts = {}

	for _, obj in ipairs(fixture:GetDescendants()) do
		if obj:IsA("BasePart") then
			local pName = obj.Name:lower()
			if obj.Material == Enum.Material.Neon or pName:find("bulb") or pName:find("neon") or pName:find("glass") or pName:find("shade") then
				obj.Material = Enum.Material.Neon
				obj.Color = GLOW_COLOR
				obj.CastShadow = false
				table.insert(neonParts, obj)
			end
		elseif obj:IsA("Light") or obj:IsA("SurfaceGui") or obj:IsA("BillboardGui") or obj:IsA("Decal") or obj:IsA("Texture") then
			if obj:IsA("Light") then
				obj.Enabled = false
			elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
				obj.Enabled = false
			end
		end
	end

	if #neonParts == 0 then return end

	local mainPart = neonParts[1]
	for _, p in ipairs(neonParts) do
		if p.Size.Magnitude > mainPart.Size.Magnitude then
			mainPart = p
		end
	end

	-- Мягкий отблеск вокруг плафонов (как оранжевое свечение на стене сверху)
	local haloLight = Instance.new("PointLight")
	haloLight.Name = "SoftWallHalo"
	haloLight.Color = TOP_HALO_COLOR
	haloLight.Brightness = 1.35
	haloLight.Range = 9
	haloLight.Shadows = false
	haloLight.Parent = mainPart

	-- Направленный вниз мягкий столб света на стену (без тёмного квадрата)
	local downHolder = Instance.new("Attachment")
	downHolder.Name = "SoftDownBeam"
	downHolder.Position = Vector3.new(0, -0.2, 0)
	downHolder.Parent = mainPart

	local spot = Instance.new("SpotLight")
	spot.Color = WARM_LIGHT_COLOR
	spot.Brightness = 2.4
	spot.Range = 16
	spot.Angle = 78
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

for _, room in ipairs(CurrentRooms:GetChildren()) do
	scanRoom(room)
end

CurrentRooms.ChildAdded:Connect(function(room)
	task.wait(0.2)
	scanRoom(room)
end)
