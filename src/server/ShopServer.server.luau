-- ShopServer.server.luau
-- Owns: buying in-game items and redeeming codes.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AssetConfig"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))

local buyItemRemote = Remotes.BuyItem
local buyResultRemote = Remotes.BuyResult
local redeemCodeRemote = Remotes.RedeemCode
local redeemResultRemote = Remotes.RedeemResult

local REDEEM_COOLDOWN = AssetConfig.Earnings.RedeemCooldown or 2

-- Build a name -> price lookup from the shared config
local ITEMS = {}
for _, item in ipairs(AssetConfig.Items) do
	ITEMS[item.Name] = item.Price
end

local itemsStore = DataStoreService:GetDataStore("PlayerItems_v1")

local loadedItems = {}    -- userId -> true only if load succeeded
local sessionItems = {}   -- userId -> {itemName = true} (usable THIS session)
local permanentItems = {} -- userId -> {itemName = true} (saved forever)
local lastRedeem = {}     -- userId -> time of last redeem attempt

local function saveItems(player)
	if not loadedItems[player.UserId] then return end
	local list = {}
	for itemName in pairs(permanentItems[player.UserId] or {}) do
		table.insert(list, itemName)
	end
	local ok, err = pcall(function()
		itemsStore:SetAsync("Items_" .. player.UserId, list)
	end)
	if not ok then
		warn("Items save failed for " .. player.Name .. ": " .. tostring(err))
	end
end

Players.PlayerAdded:Connect(function(player)
	local uid = player.UserId

local savedItems = {}
local ok, result = pcall(function()
	return itemsStore:GetAsync("Items_" .. uid)
end)
if ok then
	savedItems = result or {}
	loadedItems[uid] = true
else
	warn("Items load failed for " .. player.Name .. ": " .. tostring(result))
end

sessionItems[uid] = {}
permanentItems[uid] = {}
for _, itemName in ipairs(savedItems) do
	permanentItems[uid][itemName] = true
	sessionItems[uid][itemName] = true
end

end)

Players.PlayerRemoving:Connect(function(player)
	saveItems(player)
	loadedItems[player.UserId] = nil
	sessionItems[player.UserId] = nil
	permanentItems[player.UserId] = nil
	lastRedeem[player.UserId] = nil
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		saveItems(player)
	end
end)

-- ===== BUYING IN-GAME ITEMS =====
-- NOTE (pending team decision): bought items are session-only right now.
-- Money is spent but the item is lost on rejoin. If the team wants
-- purchases to persist, also grant permanentItems here.
buyItemRemote.OnServerEvent:Connect(function(player, itemName)
	local price = ITEMS[itemName]
	if not price then return end

local uid = player.UserId
if sessionItems[uid] and sessionItems[uid][itemName] then
	buyResultRemote:FireClient(player, "owned", itemName)
	return
end

local stats = player:FindFirstChild("leaderstats")
local money = stats and stats:FindFirstChild("Money")
if not money then return end

if money.Value >= price then
	money.Value -= price
	sessionItems[uid][itemName] = true
	buyResultRemote:FireClient(player, "bought", itemName)
else
	buyResultRemote:FireClient(player, "poor", itemName)
end

end)

-- ===== REDEEMING CODES =====
redeemCodeRemote.OnServerEvent:Connect(function(player, codeText)
	-- cooldown so a script can't brute-force codes
	local last = lastRedeem[player.UserId] or 0
	if os.clock() - last < REDEEM_COOLDOWN then
		redeemResultRemote:FireClient(player, "Slow down a moment, then try again.")
		return
	end
	lastRedeem[player.UserId] = os.clock()

-- normalize: uppercase, strip all whitespace
local code = string.upper(tostring(codeText)):gsub("%s+", "")
local itemName = AssetConfig.Codes[code]
if not itemName then
	redeemResultRemote:FireClient(player, "Invalid code.")
	return
end

local uid = player.UserId
if permanentItems[uid][itemName] then
	redeemResultRemote:FireClient(player, "You already own " .. itemName .. ".")
	return
end

-- NOTE: reward must match an item name in AssetConfig.Items to be usable.
-- Two codes currently point at items that don't exist - team to confirm.
permanentItems[uid][itemName] = true
sessionItems[uid][itemName] = true

saveItems(player)

if loadedItems[uid] then
	redeemResultRemote:FireClient(player, "Code redeemed! " .. itemName .. " is yours forever.")
else
	redeemResultRemote:FireClient(player, "Redeemed, but saving failed. Contact the owner.")
end

end)