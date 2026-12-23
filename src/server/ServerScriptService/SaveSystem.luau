local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

local Store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local Cache = {}

local SaveSystem = {}

local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not Remotes then
	Remotes = Instance.new("Folder")
	Remotes.Name = "Remotes"
	Remotes.Parent = ReplicatedStorage
end

local DataUpdate = Remotes:FindFirstChild("DataUpdate")
if not DataUpdate then
	DataUpdate = Instance.new("RemoteEvent")
	DataUpdate.Name = "DataUpdate"
	DataUpdate.Parent = Remotes
end

local DataRequested = Remotes:FindFirstChild("DataRequested")
if not DataRequested then
	DataRequested = Instance.new("RemoteEvent")
	DataRequested.Name = "DataRequested"
	DataRequested.Parent = Remotes
end

local function defaultData()
	return {
		Coins = GameConfig.StartingCoins,
		Discovered = {},
	}
end

local function notifyUpdate(player)
	local data = Cache[player]
	if data then
		DataUpdate:FireClient(player, {
			Coins = data.Coins,
			Discovered = data.Discovered,
		})
	end
end

function SaveSystem.GetData(player)
	return Cache[player]
end

function SaveSystem.NotifyUpdate(player)
	notifyUpdate(player)
end

function SaveSystem.SaveAsync(player)
	local data = Cache[player]
	if not data then
		return
	end
	local success, errorMessage = pcall(function()
		Store:SetAsync(tostring(player.UserId), data)
	end)
	if not success then
		warn("SaveSystem: failed to save " .. player.Name .. ": " .. tostring(errorMessage))
	end
end

function SaveSystem.LoadAsync(player)
	local data = defaultData()
	local success, saved = pcall(function()
		return Store:GetAsync(tostring(player.UserId))
	end)
	if success and type(saved) == "table" then
		if type(saved.Coins) == "number" then
			data.Coins = saved.Coins
		end
		if type(saved.Discovered) == "table" then
			data.Discovered = saved.Discovered
		end
	elseif not success then
		warn("SaveSystem: failed to load " .. player.Name .. ": " .. tostring(saved))
	end
	Cache[player] = data
	notifyUpdate(player)
end

DataRequested.OnServerEvent:Connect(function(player)
	notifyUpdate(player)
end)

Players.PlayerAdded:Connect(function(player)
	task.spawn(function()
		SaveSystem.LoadAsync(player)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	SaveSystem.SaveAsync(player)
	Cache[player] = nil
end)

for _, player in Players:GetPlayers() do
	task.spawn(function()
		SaveSystem.LoadAsync(player)
	end)
end

DataStoreService:BindToClose("SquishyWorldSave", function()
	local remaining = 0
	for _, player in Players:GetPlayers() do
		remaining += 1
		task.spawn(function()
			SaveSystem.SaveAsync(player)
			remaining -= 1
		end)
	end
	local timeout = os.clock() + 4
	while remaining > 0 and os.clock() < timeout do
		task.wait(0.1)
	end
end)

task.spawn(function()
	while true do
		task.wait(GameConfig.AutosaveSeconds)
		for _, player in Players:GetPlayers() do
			SaveSystem.SaveAsync(player)
		end
	end
end)

return SaveSystem
