-- UniformServer.server.luau
-- Owns: equipping uniforms (Shirt/Pants) and accessories from ServerStorage.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local AssetConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AssetConfig"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))

local equipUniformRemote = Remotes.EquipUniform
local equipAccessoryRemote = Remotes.EquipAccessory

-- Build a name -> uniform lookup
local UNIFORMS = {}
for _, uniform in ipairs(AssetConfig.Uniforms) do
	UNIFORMS[uniform.Name] = uniform
end

local function getAliveCharacter(player)
	local character = player.Character
	if not character then return nil end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return nil end
	return character, humanoid
end

-- ===== UNIFORM EQUIPPING =====
equipUniformRemote.OnServerEvent:Connect(function(player, uniformName)
	local uniform = UNIFORMS[uniformName]
	if not uniform then return end

local character, humanoid = getAliveCharacter(player)
if not character then return end

local shirt = character:FindFirstChildOfClass("Shirt")
if not shirt then
	shirt = Instance.new("Shirt")
	shirt.Parent = character
end
shirt.ShirtTemplate = uniform.Shirt

local pants = character:FindFirstChildOfClass("Pants")
if not pants then
	pants = Instance.new("Pants")
	pants.Parent = character
end
pants.PantsTemplate = uniform.Pants

end)

-- ===== ACCESSORY EQUIPPING =====
-- Accessories live in ServerStorage/Accessories, one Accessory per name.
local accessoriesFolder = ServerStorage:WaitForChild("Accessories")

local function clearGUIAccessories(character)
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Accessory") and child:GetAttribute("GUIEquipped") then
			child:Destroy()
		end
	end
end

equipAccessoryRemote.OnServerEvent:Connect(function(player, accessoryName)
	local character, humanoid = getAliveCharacter(player)
	if not character then return end

clearGUIAccessories(character)

if accessoryName ~= "" then
	local template = accessoriesFolder:FindFirstChild(accessoryName)
	if template and template:IsA("Accessory") then
		local clone = template:Clone()
		clone:SetAttribute("GUIEquipped", true)
		humanoid:AddAccessory(clone) -- handles attachment + positioning
	else
		warn("Accessory not found in folder: " .. tostring(accessoryName))
	end
end

end)