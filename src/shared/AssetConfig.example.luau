--!strict
-- AssetConfig (EXAMPLE - safe to commit)
-- The real AssetConfig.luau is gitignored: it holds real asset IDs and codes.
-- Copy this file, rename to AssetConfig.luau, fill in real values.

local AssetConfig = {}

-- Money earned per interval
AssetConfig.Earnings = {
	EarnAmount = 5,
	EarnInterval = 60, -- seconds
	AutosaveInterval = 120, -- seconds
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