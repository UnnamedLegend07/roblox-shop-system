-- Remotes.luau
-- Creates every RemoteEvent once. Any server script can require this;
-- the ModuleScript is cached, so remotes are never duplicated.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local function makeRemote(name)
	local existing = ReplicatedStorage:FindFirstChild(name)
	if existing then
		return existing
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = ReplicatedStorage
	return remote
end

Remotes.EquipUniform = makeRemote("EquipUniform")
Remotes.EquipAccessory = makeRemote("EquipAccessory")
Remotes.BuyItem = makeRemote("BuyItem")
Remotes.BuyResult = makeRemote("BuyResult")
Remotes.RedeemCode = makeRemote("RedeemCode")
Remotes.RedeemResult = makeRemote("RedeemResult")

return Remotes