-- !Important : 
-- This is an example config file. The real one is gitignored and should not be committed.
-- Pls copy and rename to AssetConfig.luau and fill in the real values for your game.
local AssetConfig = {}

-- Money earned per interval
AssetConfig.Earnings = {
	EarnAmount = 5,  -- amount of money earned per interval
	EarnInterval = 60, -- seconds
	AutosaveInterval = 120, -- seconds (Change it to a lower value for testing)
	RedeemCooldown = 2, -- seconds
}

AssetConfig.Animations = {
	{Name = "Wave", Id = "rbxassetid://0"},
	{Name = "Dance", Id = "rbxassetid://0"},
}

AssetConfig.Gamepasses = {
	{Name = "2x Money", Id = 0, Image = "rbxassetid://0"},
}

-- In-game items purchasable with money
AssetConfig.Items = {
	{Name = "Example Item", Price = 100, Image = "rbxassetid://0"},
}

-- Uniforms: shirt/pants template IDs + shop thumbnail
AssetConfig.Uniforms = {
	{Name = "Uniform 1", Shirt = "rbxassetid://0", Pants = "rbxassetid://0", Image = "rbxassetid://0"},
}

-- Accessories must exist in ServerStorage/Accessories by the same Name
AssetConfig.Accessories = {
	{Name = "Example Accessory", Image = "rbxassetid://0"},
}

-- Redeem codes: code -> item Name from AssetConfig.Items
AssetConfig.Codes = {
	["EXAMPLECODE"] = "Example Item",
}

return AssetConfig