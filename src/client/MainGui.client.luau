-- MainGui.client.luau
-- The shop UI: money display, panels for animations/shop/uniforms.
-- All item/animation/uniform/accessory data now comes from AssetConfig.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local mainFrame = script.Parent
local screenGui = mainFrame.Parent -- the ScreenGui (shopnothers)

-- ===== SINGLE SOURCE OF TRUTH =====
local AssetConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AssetConfig"))

local ANIMATIONS = AssetConfig.Animations
local GAMEPASSES = AssetConfig.Gamepasses
local INGAME_ITEMS = AssetConfig.Items
local UNIFORMS_DISPLAY = AssetConfig.Uniforms
local ACCESSORIES_DISPLAY = AssetConfig.Accessories

local equipUniformRemote = ReplicatedStorage:WaitForChild("EquipUniform")
local equipAccessoryRemote = ReplicatedStorage:WaitForChild("EquipAccessory")
local buyItemRemote = ReplicatedStorage:WaitForChild("BuyItem")
local buyResultRemote = ReplicatedStorage:WaitForChild("BuyResult")
local redeemCodeRemote = ReplicatedStorage:WaitForChild("RedeemCode")
local redeemResultRemote = ReplicatedStorage:WaitForChild("RedeemResult")

-- ===== 1. MONEY DISPLAY =====
local moneyDisplay = mainFrame:WaitForChild("MoneyDisplay")
local moneyCount = moneyDisplay:WaitForChild("MoneyCount")
local leaderstats = player:WaitForChild("leaderstats")
local money = leaderstats:WaitForChild("Money")

local function updateMoney()
	moneyCount.Text = "\u{A7A6}" .. money.Value
end
money.Changed:Connect(updateMoney)
updateMoney()

-- ===== PANEL FACTORY =====
local openFrame = nil

local function closeOpenPanel()
	if openFrame then
		openFrame.Visible = false
		openFrame = nil
	end
end

local function getPanel(button, name, width, height)
	local panel = screenGui:FindFirstChild(name .. "Panel")
	if not panel then
		panel = Instance.new("Frame")
		panel.Name = name .. "Panel"
		panel.Size = UDim2.new(0, width or 320, 0, height or 380)
		panel.AnchorPoint = Vector2.new(0.5, 0.5)
		panel.Position = UDim2.new(0.5, 0, 0.5, 0)
		panel.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
		panel.BorderSizePixel = 0
		panel.Visible = false

	-- Title bar
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -40, 0, 36)
	title.Position = UDim2.new(0, 10, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = name
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 18
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = panel

	-- Dragging
	local dragging = false
	local dragStart, startPos
	title.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = panel.Position
		end
	end)
	title.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			panel.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)

	-- Close button
	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 36, 0, 36)
	closeBtn.Position = UDim2.new(1, -36, 0, 0)
	closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.new(1, 1, 1)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 16
	closeBtn.Parent = panel
	closeBtn.MouseButton1Click:Connect(closeOpenPanel)

	-- Body
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, -16, 1, -46)
	body.Position = UDim2.new(0, 8, 0, 40)
	body.BackgroundTransparency = 1
	body.Parent = panel

	panel.Parent = screenGui
end
panel.Visible = false
return panel

end

local function newScroll(parent)
	local list = Instance.new("ScrollingFrame")
	list.Active = true
	list.Size = UDim2.new(1, 0, 1, 0)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	list.Parent = parent
	return list
end

local function makeEntryButton(parent, text, onClick, imageId)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -8, 0, 44)
	btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Text = text
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 14
	btn.Parent = parent
	if imageId and imageId ~= "rbxassetid://0" then
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.new(0, 34, 0, 34)
		img.Position = UDim2.new(0, 5, 0.5, -17)
		img.BackgroundTransparency = 1
		img.Image = imageId
		img.Parent = btn
	end
	btn.MouseButton1Click:Connect(onClick)
	return btn
end

local function getClickTarget(container)
	local textBtn = container:FindFirstChildWhichIsA("TextButton")
	if textBtn then return textBtn end
	local imageBtn = container:FindFirstChildWhichIsA("ImageButton")
	if imageBtn then return imageBtn end
	return container
end

local function togglePanel(button, name, width, height)
	local panel = getPanel(button, name, width, height)
	if openFrame == panel then
		closeOpenPanel()
		return
	end
	closeOpenPanel()
	panel.Visible = true
	openFrame = panel
end

-- ===== 2. ANIMATIONS =====
local currentTrack
local loadedTracks = {}

local function playAnimation(animId)
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoid = character:WaitForChild("Humanoid")
	local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator")
	if currentTrack then
		currentTrack:Stop()
		currentTrack = nil
	end
	if loadedTracks[animId] then
		currentTrack = loadedTracks[animId]
	else
		local anim = Instance.new("Animation")
		anim.AnimationId = animId
		currentTrack = animator:LoadAnimation(anim)
		loadedTracks[animId] = currentTrack
	end
	currentTrack:Play()
end

local animationsButton = mainFrame:WaitForChild("AnimationsButton")
do
	local panel = getPanel(animationsButton, "Animations", 260, 280)
	local body = panel:FindFirstChild("Body")
	local list = newScroll(body)
	for _, anim in ipairs(ANIMATIONS) do
		makeEntryButton(list, anim.Name, function()
			playAnimation(anim.Id)
		end)
	end
	getClickTarget(animationsButton).MouseButton1Click:Connect(function()
		togglePanel(animationsButton, "Animations", 260, 280)
	end)
end

-- ===== 3. SHOP =====
local shopButton = mainFrame:WaitForChild("ShopButton")
do
	local panel = getPanel(shopButton, "Shop", 360, 320)
	local body = panel:FindFirstChild("Body")

local tabRow = Instance.new("Frame")
tabRow.Size = UDim2.new(1, 0, 0, 30)
tabRow.BackgroundTransparency = 1
tabRow.Parent = body
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)
tabLayout.Parent = tabRow

local contents = {}
local tabButtons = {}

local function selectTab(index)
	for i, content in ipairs(contents) do
		content.Visible = (i == index)
	end
	for i, b in ipairs(tabButtons) do
		b.BackgroundColor3 = (i == index) and Color3.fromRGB(90, 90, 110) or Color3.fromRGB(60, 60, 70)
	end
end

for i, label in ipairs({"Gamepasses", "Items", "Codes"}) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1/3, -4, 1, 0)
	b.Text = label
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	b.BorderSizePixel = 0
	b.Parent = tabRow
	b.MouseButton1Click:Connect(function()
		selectTab(i)
	end)
	table.insert(tabButtons, b)
end

-- Tab 1: Gamepasses
local passList = newScroll(body)
passList.Position = UDim2.new(0, 0, 0, 38)
passList.Size = UDim2.new(1, 0, 1, -38)
table.insert(contents, passList)

-- Tab 2: In-game items
local itemList = newScroll(body)
itemList.Position = UDim2.new(0, 0, 0, 38)
itemList.Size = UDim2.new(1, 0, 1, -38)
table.insert(contents, itemList)

-- Tab 3: Codes
local codesFrame = Instance.new("Frame")
codesFrame.Size = UDim2.new(1, 0, 1, -38)
codesFrame.Position = UDim2.new(0, 0, 0, 38)
codesFrame.BackgroundTransparency = 1
codesFrame.Parent = body
table.insert(contents, codesFrame)

-- Gamepass entries
for _, pass in ipairs(GAMEPASSES) do
	makeEntryButton(passList, pass.Name, function()
		MarketplaceService:PromptGamePassPurchase(player, pass.Id)
	end, pass.Image)
end

-- In-game item entries
local itemButtons = {}
local baseText = {}
local ownedItems = {}
for _, item in ipairs(INGAME_ITEMS) do
	baseText[item.Name] = item.Name .. "  -  \u{A7A6}" .. item.Price
	local b = makeEntryButton(itemList, baseText[item.Name], function()
		buyItemRemote:FireServer(item.Name)
	end, item.Image)
	itemButtons[item.Name] = b
end

buyResultRemote.OnClientEvent:Connect(function(kind, itemName)
	local b = itemButtons[itemName]
	if not b then return end
	if kind == "bought" or kind == "owned" then
		ownedItems[itemName] = true
		b.Text = "[Owned] " .. itemName
	elseif kind == "poor" then
		b.Text = "Not enough money!"
		task.delay(2, function()
			if not ownedItems[itemName] then
				b.Text = baseText[itemName]
			end
		end)
	end
end)

-- Codes tab UI
local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.new(1, -8, 0, 40)
codeBox.Position = UDim2.new(0, 4, 0, 8)
codeBox.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
codeBox.TextColor3 = Color3.new(1, 1, 1)
codeBox.PlaceholderText = "Enter code..."
codeBox.Text = ""
codeBox.Font = Enum.Font.Gotham
codeBox.TextSize = 14
codeBox.ClearTextOnFocus = false
codeBox.Parent = codesFrame

local redeemBtn = Instance.new("TextButton")
redeemBtn.Size = UDim2.new(1, -8, 0, 36)
redeemBtn.Position = UDim2.new(0, 4, 0, 56)
redeemBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 70)
redeemBtn.Text = "Redeem"
redeemBtn.TextColor3 = Color3.new(1, 1, 1)
redeemBtn.Font = Enum.Font.GothamBold
redeemBtn.TextSize = 14
redeemBtn.BorderSizePixel = 0
redeemBtn.Parent = codesFrame

local resultLabel = Instance.new("TextLabel")
resultLabel.Size = UDim2.new(1, -8, 0, 80)
resultLabel.Position = UDim2.new(0, 4, 0, 100)
resultLabel.BackgroundTransparency = 1
resultLabel.TextColor3 = Color3.new(1, 1, 1)
resultLabel.TextWrapped = true
resultLabel.Font = Enum.Font.Gotham
resultLabel.TextSize = 14
resultLabel.Text = ""
resultLabel.Parent = codesFrame

redeemBtn.MouseButton1Click:Connect(function()
	if codeBox.Text ~= "" then
		redeemCodeRemote:FireServer(codeBox.Text)
	end
end)

redeemResultRemote.OnClientEvent:Connect(function(message)
	resultLabel.Text = message
end)

selectTab(1)
getClickTarget(shopButton).MouseButton1Click:Connect(function()
	togglePanel(shopButton, "Shop", 360, 320)
end)

end

-- ===== 4. UNIFORMS + ACCESSORIES =====
local uniformsButton = mainFrame:WaitForChild("UniformsButton")
do
	local panel = getPanel(uniformsButton, "Uniforms", 340, 380)
	local body = panel:FindFirstChild("Body")

-- Tab row
local tabRow = Instance.new("Frame")
tabRow.Size = UDim2.new(1, 0, 0, 30)
tabRow.BackgroundTransparency = 1
tabRow.Parent = body
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)
tabLayout.Parent = tabRow

local contents = {}
local tabButtons = {}
local function selectTab(index)
	for i, content in ipairs(contents) do
		content.Visible = (i == index)
	end
	for i, b in ipairs(tabButtons) do
		b.BackgroundColor3 = (i == index) and Color3.fromRGB(90, 90, 110) or Color3.fromRGB(60, 60, 70)
	end
end
for i, label in ipairs({"Uniforms", "Accessories"}) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.5, -4, 1, 0)
	b.Text = label
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	b.BorderSizePixel = 0
	b.Parent = tabRow
	b.MouseButton1Click:Connect(function() selectTab(i) end)
	table.insert(tabButtons, b)
end

-- Card grid builder
local function makeGrid()
	local scroll = Instance.new("ScrollingFrame")
	scroll.Active = true
	scroll.Size = UDim2.new(1, 0, 1, -38)
	scroll.Position = UDim2.new(0, 0, 0, 38)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.Parent = body
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -8, 0, 150)
	grid.CellPadding = UDim2.new(0, 8, 0, 8)
	grid.Parent = scroll
	return scroll
end

local function makeCard(parent, displayName, imageId, onClick)
	local card = Instance.new("TextButton")
	card.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	card.BorderSizePixel = 0
	card.Text = ""
	card.Parent = parent
	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(1, -12, 1, -34)
	img.Position = UDim2.new(0, 6, 0, 6)
	img.BackgroundTransparency = 1
	img.Image = imageId
	img.ScaleType = Enum.ScaleType.Fit
	img.Parent = card
	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, 0, 0, 24)
	name.Position = UDim2.new(0, 0, 1, -26)
	name.BackgroundTransparency = 1
	name.Text = displayName
	name.TextColor3 = Color3.new(1, 1, 1)
	name.Font = Enum.Font.GothamBold
	name.TextSize = 13
	name.Parent = card
	card.MouseButton1Click:Connect(onClick)
end

-- Tab 1: Uniforms
local uniformGrid = makeGrid()
table.insert(contents, uniformGrid)
for _, uniform in ipairs(UNIFORMS_DISPLAY) do
	makeCard(uniformGrid, uniform.Name, uniform.Image, function()
		equipUniformRemote:FireServer(uniform.Name)
	end)
end

-- Tab 2: Accessories
local accGrid = makeGrid()
table.insert(contents, accGrid)
makeCard(accGrid, "None", "rbxassetid://0", function()
	equipAccessoryRemote:FireServer("")
end)
for _, acc in ipairs(ACCESSORIES_DISPLAY) do
	makeCard(accGrid, acc.Name, acc.Image, function()
		equipAccessoryRemote:FireServer(acc.Name)
	end)
end

selectTab(1)
getClickTarget(uniformsButton).MouseButton1Click:Connect(function()
	togglePanel(uniformsButton, "Uniforms", 340, 380)
end)

end

-- ===== 5. HIDE UI TOGGLE =====
local hideBtn = Instance.new("TextButton")
hideBtn.Name = "HideUIButton"
hideBtn.Size = UDim2.new(0, 70, 0, 28)
hideBtn.AnchorPoint = Vector2.new(1, 0)
hideBtn.Position = UDim2.new(1, -10, 0, 10) -- top-right corner
hideBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
hideBtn.Text = "Hide UI"
hideBtn.TextColor3 = Color3.new(1, 1, 1)
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 13
hideBtn.BorderSizePixel = 0
hideBtn.Parent = screenGui

local uiHidden = false

hideBtn.MouseButton1Click:Connect(function()
	uiHidden = not uiHidden
	if uiHidden then
		closeOpenPanel()
		mainFrame.Visible = false
		hideBtn.Text = "Show UI"
	else
		mainFrame.Visible = true
		hideBtn.Text = "Hide UI"
	end
end)