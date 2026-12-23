local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local DataUpdate = Remotes:WaitForChild("DataUpdate")
local DataRequested = Remotes:WaitForChild("DataRequested")
local DiscoveryResult = Remotes:WaitForChild("DiscoveryResult")

local PlayerData = {
	Coins = 0,
	Discovered = {},
}

DataUpdate.Event:Connect(function(data)
	PlayerData.Coins = data.Coins
	PlayerData.Discovered = data.Discovered
	print("Coins:", PlayerData.Coins)
end)

DiscoveryResult.Event:Connect(function(result)
	if result.Success then
		print(string.format(
			"You discovered %s (%s)! New: %s, owned: %d",
			result.Squishy,
			result.Rarity,
			tostring(result.IsNew),
			result.DuplicateCount
		))
	else
		print("Discovery failed:", result.Reason)
	end
end)

DataRequested:FireServer()

return PlayerData
