local hints = {
	"You seem to have freeze'd out...",
	"Maybe something that can keep you warm?"
}

local HEIGHT_OFFSET = 11.5

local rep = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local G = getgenv()

G.LoadGithubModel = function(url)
	if not (writefile and getcustomasset and request) then return nil end

	local function generateFileName(u)
		local hash = 0
		for i = 1, #u do
			hash = (hash * 31 + string.byte(u, i)) % 2^32
		end
		return "frost_" .. tostring(hash) .. ".rbxm"
	end

	local fileName = generateFileName(url)
	local success, exists = pcall(function()
		return isfile and isfile(fileName)
	end)

	if success and exists then
		local assetId = getcustomasset(fileName)
		local loadSuccess, result = pcall(function()
			return game:GetObjects(assetId)[1]
		end)
		if loadSuccess and result then return result end
	end

	local response = request({Url = url, Method = "GET"})
	if not response or response.StatusCode ~= 200 then return nil end

	writefile(fileName, response.Body)
	local assetId = getcustomasset(fileName)
	local loadSuccess, result = pcall(function()
		return game:GetObjects(assetId)[1]
	end)

	if loadSuccess and result then return result end
	return nil
end

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local frostURL = "https://" .. ghHost .. "/Francisco1692qzd/Doors-Hotel-Hardcore/main/newFrostbite.rbxm"

task.spawn(function()
	local gameData = rep:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	if latestRoom.Value == 50 or latestRoom.Value == 100 then return end

	local room = workspace.CurrentRooms:FindFirstChild(tostring(latestRoom.Value))
	if not room then return end

	local camera = workspace.CurrentCamera
	local camShake = nil
	local shakeOk, cameraShaker = pcall(function()
		return require(rep:WaitForChild("CameraShaker"))
	end)

	if shakeOk and cameraShaker then
		camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
			camera.CFrame = camera.CFrame * cf
		end)
		camShake:Start()
	end

	local player = Players.LocalPlayer
	local entity = G.LoadGithubModel and G.LoadGithubModel(frostURL)
	if not entity then
		if camShake then camShake:Stop() end
		return
	end

	local staticSound = nil
	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
		elseif obj:IsA("Sound") then
			if obj.Name == "Static Effect" then
				staticSound = obj
			else
				obj:Stop()
				obj.Volume = 0
			end
		end
	end

	entity.Parent = workspace

	local part = entity:FindFirstChild("Part") or entity:FindFirstChildWhichIsA("BasePart")
	if not part then
		if camShake then camShake:Stop() end
		entity:Destroy()
		return
	end

	local spawnCFrame
	local nodes = room:FindFirstChild("Nodes")
	local childrenNodes = nodes and nodes:GetChildren() or {}

	if #childrenNodes > 0 then
		local randomNode = childrenNodes[math.random(1, #childrenNodes)]
		spawnCFrame = randomNode.CFrame * CFrame.new(math.random(-4, 4), HEIGHT_OFFSET, math.random(-4, 4))
	else
		local roomCF, roomSize = room:GetBoundingBox()
		local floorY = room:FindFirstChild("RoomStart") and room.RoomStart.Position.Y or (roomCF.Position.Y - roomSize.Y / 2)
		spawnCFrame = CFrame.new(roomCF.Position.X, floorY + HEIGHT_OFFSET, roomCF.Position.Z)
	end

	if entity:IsA("Model") then
		entity:PivotTo(spawnCFrame)
	else
		part.CFrame = spawnCFrame
	end

	if staticSound then
		staticSound.Looped = true
		staticSound.Volume = 1.5
		staticSound:Play()
	end

	local shaking = true
	local active = false
	local turn1 = true

	task.spawn(function()
		while entity and entity.Parent and turn1 do
			task.wait(0.5)
			if shaking and camShake then
				camShake:ShakeOnce(14, 30, 0, 4)
			end
		end
	end)

	task.wait(5.33)
	shaking = false
	turn1 = false

	if staticSound and staticSound.Parent then
		TweenService:Create(staticSound, TweenInfo.new(1.2), {Volume = 0}):Play()
		task.delay(1.25, function()
			if staticSound and staticSound.Parent then
				staticSound:Stop()
				staticSound:Destroy()
			end
		end)
	end

	task.wait(2.8)
	active = true

			local frostCC = Instance.new("ColorCorrectionEffect")
	frostCC.Name = "FrostbiteColorCorrection"
	frostCC.TintColor = Color3.fromRGB(255, 255, 255)
	frostCC.Saturation = 0
	frostCC.Contrast = 0
	frostCC.Brightness = 0
	frostCC.Parent = Lighting

	TweenService:Create(frostCC, TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		TintColor = Color3.fromRGB(0, 65, 255),
		Saturation = 0.15,
		Contrast = 0.45,
		Brightness = -0.08
	}):Play()

	local frostGlow = Instance.new("PointLight")
	frostGlow.Color = Color3.fromRGB(0, 85, 255)
	frostGlow.Brightness = 0
	frostGlow.Range = 55
	frostGlow.Shadows = false
	frostGlow.Parent = part

	TweenService:Create(frostGlow, TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		Brightness = 4.5
	}):Play()

	task.spawn(function()
		while entity and entity.Parent and active do
			task.wait(0.5)
			if not shaking and camShake then
				camShake:ShakeOnce(20, 30, 0, 3)
			end
		end
	end)

	local attachment = entity:FindFirstChild("Attachment", true)
	if attachment then
		local heylois = attachment:FindFirstChild("Heylois")
		local face = attachment:FindFirstChild("face")
		if heylois then heylois.Enabled = true end
		if face then face.Enabled = true end
	end

	task.delay(1.3, function()
		task.spawn(function()
			while active and entity and entity.Parent do
				local char = player.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if char and hum and hum.Health > 0 then
					local hasHeat = false
					local tool = char:FindFirstChild("Lighter") or char:FindFirstChild("Candle")

					if tool then
						for _, obj in ipairs(tool:GetDescendants()) do
							if obj:IsA("PointLight") and obj.Enabled then
								hasHeat = true
								break
							end
						end
					end

					if not hasHeat then
						hum:TakeDamage(5)
						if not (hum.Health > 0) then
							pcall(function()
								rep.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Frostbite"
								if rep:FindFirstChild("RemotesFolder") then
									firesignal(rep.RemotesFolder.DeathHint.OnClientEvent, hints, "Blue")
								elseif rep:FindFirstChild("Bricks") then
									firesignal(rep.Bricks.DeathHint.OnClientEvent, hints)
								end
							end)
							break
						end
					end
				end
				task.wait(1)
			end
		end)
	end)

	latestRoom.Changed:Wait()

	shaking = true
	active = false

	if attachment then
		local heylois = attachment:FindFirstChild("Heylois")
		local face = attachment:FindFirstChild("face")
		if heylois then heylois.Enabled = false end
		if face then face.Enabled = false end
	end

	TweenService:Create(frostGlow, TweenInfo.new(2.0), {
		Brightness = 0
	}):Play()

	task.spawn(function()
		local steps = 6
		for i = 1, steps do
			if camShake then
				local mag = 20 * (1 - ((i - 1) / steps))
				camShake:ShakeOnce(mag, 30, 0, 1.5)
			end
			task.wait(0.5)
		end
		if camShake then camShake:Stop() end
	end)

	task.delay(6, function()
		if frostCC and frostCC.Parent then
			TweenService:Create(frostCC, TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				TintColor = Color3.fromRGB(255, 255, 255),
				Saturation = 0,
				Contrast = 0,
				Brightness = 0
			}):Play()
			Debris:AddItem(frostCC, 2.6)
		end
	end)

	task.wait(2.6)
	if entity then entity:Destroy() end
end)
