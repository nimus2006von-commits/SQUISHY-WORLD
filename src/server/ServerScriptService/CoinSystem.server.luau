local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local SaveSystem = require(script.Parent:WaitForChild("SaveSystem"))

local CoinsFolder = Workspace:FindFirstChild("Coins")
if not CoinsFolder then
	warn("CoinSystem: Workspace.Coins folder not found. Coin collection is disabled.")
	return
end

local function setupCoin(part)
	local prompt = part:FindFirstChildOfClass("ProximityPrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "CollectCoin"
		prompt.ActionText = "Collect coin"
		prompt.ObjectText = GameConfig.CoinValue .. " coin"
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = 5
		prompt.Parent = part
	end

	prompt.Triggered:Connect(function(player)
		if not prompt.Enabled then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root or (root.Position - part.Position).Magnitude > 10 then
			return
		end
		local data = SaveSystem.GetData(player)
		if not data then
			return
		end
		prompt.Enabled = false
		data.Coins += GameConfig.CoinValue
		SaveSystem.NotifyUpdate(player)
		task.delay(GameConfig.CoinRespawnSeconds, function()
			if part.Parent then
				prompt.Enabled = true
			end
		end)
	end)
end

for _, part in CoinsFolder:GetChildren() do
	if part:IsA("BasePart") then
		setupCoin(part)
	end
end

CoinsFolder.ChildAdded:Connect(function(part)
	if part:IsA("BasePart") then
		setupCoin(part)
	end
end)
