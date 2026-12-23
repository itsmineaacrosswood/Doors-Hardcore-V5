local G = getgenv()
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local MODEL_URL = "https://" .. ghHost .. "/Francisco1692qzd/RevivedOldHardcore/main/oldShocker.rbxm"

G.LoadGithubModel = function(url)
	if not (writefile and getcustomasset and request) then return nil end

	local function generateFileName(u)
		local hash = 0
		for i = 1, #u do
			hash = (hash * 31 + string.byte(u, i)) % 2^32
		end
		return "shocker_final_fix_" .. tostring(hash) .. ".rbxm"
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
		if loadSuccess and result then
			return result
		end
	end

	local okReq, response = pcall(request, {Url = url, Method = "GET"})
	if not okReq or not response or response.StatusCode ~= 200 or not response.Body then return nil end

	pcall(writefile, fileName, response.Body)
	local assetId = getcustomasset(fileName)

	local loadSuccess, result = pcall(function()
		return game:GetObjects(assetId)[1]
	end)
	return loadSuccess and result or nil
end

local function SpawnShocker()
	local LP = game.Players.LocalPlayer
	local Char = LP.Character or LP.CharacterAdded:Wait()
	local Hum = Char:WaitForChild("Humanoid")
	local Root = Char:WaitForChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera
	local cameraShaker = require(game.ReplicatedStorage.CameraShaker)
	local camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
		cam.CFrame = cam.CFrame * cf
	end)
	camShake:Start()

	local entity = G.LoadGithubModel(MODEL_URL)
	if not entity then return end

	local mainPart = entity:FindFirstChild("OOGA BOOGAAAA")
	if not mainPart then return end

	entity.PrimaryPart = mainPart
	mainPart.Anchored = true
	mainPart.CanCollide = true

	entity:PivotTo(Root.CFrame * CFrame.new(0, 0, -12))
	entity.Parent = workspace

	local spawnSound = entity:FindFirstChild("PlaySound")
	local attackSound = mainPart:FindFirstChild("HORROR SCREAM 15")

	if spawnSound then spawnSound:Play() end

	local lookingTime = 0
	local hasAttacked = false

	local function isPlayerLooking()
		local entityPos = mainPart.Position
		local vector, onScreen = cam:WorldToViewportPoint(entityPos)
		if not onScreen then return false end

		local cameraToEntity = (entityPos - cam.CFrame.Position).Unit
		local dotProduct = cameraToEntity:Dot(cam.CFrame.LookVector)
		return dotProduct > 0.7
	end

	for _, v in pairs(entity:GetChildren()) do
		if v:IsA("Sound") and v.Name == "PlaySound" then
			if v.PlayOnRemove == true then v.PlayOnRemove = false end
		end
	end

	task.wait(0.1)
	if not isPlayerLooking() then
		mainPart.Anchored = false
		mainPart.CanCollide = false
		if getgenv().GrantHardcoreAchievement then
			getgenv().GrantHardcoreAchievement("Shocker")
		end
		task.wait(6)
		if entity then entity:Destroy() end
		return
	end

	task.spawn(function()
		local lastLookState = isPlayerLooking()
		local timeSinceLastLook = 0

		while entity and entity.Parent and not hasAttacked do
			task.wait(0.05)
			local currentLookState = isPlayerLooking()

			if currentLookState then
				if not lastLookState then
					lookingTime = 0
				end
				lookingTime = lookingTime + 0.05
				timeSinceLastLook = 0
			else
				timeSinceLastLook = timeSinceLastLook + 0.05

				if lookingTime > 0.1 and lookingTime < 1.9 and timeSinceLastLook > 0.1 then
					mainPart.Anchored = false
					mainPart.CanCollide = false
					if getgenv().GrantHardcoreAchievement then
						getgenv().GrantHardcoreAchievement("Shocker")
					end
					task.wait(6)
					if entity then entity:Destroy() end
					break
				end

				if timeSinceLastLook > 0.5 then
					lookingTime = 0
				end
			end

			lastLookState = currentLookState

			if lookingTime >= 1.9 and not hasAttacked then
				hasAttacked = true
				if attackSound then attackSound:Play() end

				mainPart.Anchored = true
				mainPart.CanCollide = true

				local attackTween = game:GetService("TweenService"):Create(mainPart,
					TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
					{CFrame = Root.CFrame}
				)
				attackTween:Play()

				task.delay(0.37, function()
					if Hum and Hum.Health > 0 then
						Hum:TakeDamage(25)
						camShake:Shake(cameraShaker.Presets.Explosion)

						local statsFolder = game.ReplicatedStorage:FindFirstChild("GameStats")
						if statsFolder then
							local playerStat = statsFolder:FindFirstChild("Player_" .. Char.Name)
							if playerStat and playerStat:FindFirstChild("Total") then
								local total = playerStat.Total
								if total:FindFirstChild("DeathCause") then
									total.DeathCause.Value = "Shocker"
								end
							end
						end

						local hints = {
							"You died to who you call Shocker...",
							"Don't look at it or it stuns you!"
						}

						if ReplicatedStorage:FindFirstChild("RemotesFolder") then
							local remotesFolder = ReplicatedStorage:FindFirstChild("RemotesFolder")
							if remotesFolder:FindFirstChild("DeathHint") then
								firesignal(remotesFolder.DeathHint.OnClientEvent, hints, "Blue")
							end
						elseif ReplicatedStorage:FindFirstChild("Bricks") then
							local remotesFolder = ReplicatedStorage:FindFirstChild("Bricks")
							if remotesFolder:FindFirstChild("DeathHint") then
								firesignal(remotesFolder.DeathHint.OnClientEvent, hints)
							end
						end
					end
				end)

				attackTween.Completed:Wait()
				task.wait(0.75)
				if entity then entity:Destroy() end
				break
			end
		end
	end)
end

task.spawn(SpawnShocker)
