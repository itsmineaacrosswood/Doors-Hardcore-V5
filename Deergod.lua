-- Deergod Fixed (V5)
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
           badge.Value = true
        end
    end)
end

task.spawn(function() pcall(DeerGod) end)

	if getgenv().GrantHardcoreAchievement then
		getgenv().GrantHardcoreAchievement("DeerGod")
end
