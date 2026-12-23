local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local SaveSystem = require(script.Parent:WaitForChild("SaveSystem"))

local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local DiscoveryResult = Remotes:FindFirstChild("DiscoveryResult")
if not DiscoveryResult then
	DiscoveryResult = Instance.new("RemoteEvent")
	DiscoveryResult.Name = "DiscoveryResult"
	DiscoveryResult.Parent = Remotes
end

local function rollRarity()
	local total = 0
	for _, rarity in GameConfig.Rarities do
		total += rarity.Weight
	end
	local roll = math.random(total)
	for _, rarity in GameConfig.Rarities do
		roll -= rarity.Weight
		if roll <= 0 then
			return rarity
		end
	end
	return GameConfig.Rarities[#GameConfig.Rarities]
end

local function pickSquishy(rarityName)
	local matches = {}
	for _, squishy in GameConfig.Squishies do
		if squishy.Rarity == rarityName then
			table.insert(matches, squishy)
		end
	end
	if #matches == 0 then
		return nil
	end
	return matches[math.random(#matches)]
end

local Station = Workspace:FindFirstChild("DiscoveryStation")
if not Station or not Station:IsA("BasePart") then
	warn("DiscoverySystem: Workspace.DiscoveryStation part not found. Discovery is disabled.")
	return
end

local prompt = Station:FindFirstChildOfClass("ProximityPrompt")
if not prompt then
	prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Discover"
	prompt.ActionText = "Discover squishy"
	prompt.ObjectText = GameConfig.DiscoveryCost .. " coins"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 5
	prompt.Parent = Station
end

prompt.Triggered:Connect(function(player)
	local data = SaveSystem.GetData(player)
	if not data then
		return
	end
	if data.Coins < GameConfig.DiscoveryCost then
		DiscoveryResult:FireClient(player, { Success = false, Reason = "NotEnoughCoins" })
		return
	end
	local rarity = rollRarity()
	local squishy = pickSquishy(rarity.Name)
	if not squishy then
		warn("DiscoverySystem: no squishy configured for rarity " .. rarity.Name)
		return
	end
	data.Coins -= GameConfig.DiscoveryCost
	local count = (data.Discovered[squishy.Name] or 0) + 1
	data.Discovered[squishy.Name] = count
	SaveSystem.NotifyUpdate(player)
	DiscoveryResult:FireClient(player, {
		Success = true,
		Squishy = squishy.Name,
		Rarity = squishy.Rarity,
		IsNew = count == 1,
		DuplicateCount = count,
		Coins = data.Coins,
	})
end)
