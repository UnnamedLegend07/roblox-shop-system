-- MoneyServer.server.luau
-- Owns: leaderstats, the earn loop, and money DataStore load/save.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AssetConfig"))

local EARN_AMOUNT = AssetConfig.Earnings.EarnAmount
local EARN_INTERVAL = AssetConfig.Earnings.EarnInterval
local AUTOSAVE_INTERVAL = AssetConfig.Earnings.AutosaveInterval

local moneyStore = DataStoreService:GetDataStore("PlayerMoney_v1")

-- userId -> true ONLY if that player's money loaded successfully.
-- If load failed, we never save - otherwise a bug could wipe real data.
local loadedMoney = {}

local function getMoney(player)
	local stats = player:FindFirstChild("leaderstats")
	return stats and stats:FindFirstChild("Money")
end

local function saveMoney(player)
	if not loadedMoney[player.UserId] then return end
	local money = getMoney(player)
	if not money then return end
	local ok, err = pcall(function()
		moneyStore:SetAsync("Money_" .. player.UserId, money.Value)
	end)
	if not ok then
		warn("Money save failed for " .. player.Name .. ": " .. tostring(err))
	end
end

Players.PlayerAdded:Connect(function(player)
	local savedMoney = 0
	local ok, result = pcall(function()
		return moneyStore:GetAsync("Money_" .. player.UserId)
	end)
	if ok then
		savedMoney = tonumber(result) or 0
		loadedMoney[player.UserId] = true
	else
		warn("Money load failed for " .. player.Name .. ": " .. tostring(result))
	end

local leaderstats = Instance.new("Folder")
leaderstats.Name = "leaderstats"
leaderstats.Parent = player

local money = Instance.new("IntValue")
money.Name = "Money"
money.Value = savedMoney
money.Parent = leaderstats

-- earn loop: pays out every EARN_INTERVAL while the player is in the game
task.spawn(function()
	while player.Parent do
		task.wait(EARN_INTERVAL)
		if player.Parent then
			money.Value += EARN_AMOUNT
		end
	end
end)

-- autosave loop
task.spawn(function()
	while player.Parent do
		task.wait(AUTOSAVE_INTERVAL)
		saveMoney(player)
	end
end)

end)

Players.PlayerRemoving:Connect(function(player)
	saveMoney(player)
	loadedMoney[player.UserId] = nil
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		saveMoney(player)
	end
end)