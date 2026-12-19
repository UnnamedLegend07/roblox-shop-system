# Studio Setup - the GUI skeleton

The client script (MainGui.client.luau) builds all the panels, tabs and buttons
in code. But it expects a small skeleton to already exist in Studio, because it
starts with:

local mainFrame = script.Parent
local screenGui = mainFrame.Parent

Build this in the Explorer before connecting with Rojo:

StarterGui
  ScreenGui  (name: "Shop and others")
    Frame  (name: "MainFrame")
      LocalScript  (name: "MainGui")   <- the client script
      TextLabel    (name: "MoneyDisplay")
        TextLabel  (name: "MoneyCount")
      TextButton   (name: "ShopButton")
      TextButton   (name: "UniformsButton")
      TextButton   (name: "AnimationsButton")

Key properties for MainFrame (bottom-left, like in game):

- AnchorPoint: 0, 1
- Position: {0, 10}, {1, -10}
- Size: {0, 340}, {0, 60}
- BackgroundTransparency: whatever look you want - the script only reads
  MoneyDisplay, the three buttons and its own parent.

Important details:

- The names must match exactly - the script uses WaitForChild("MoneyDisplay"),
  WaitForChild("ShopButton"), etc. A typo = infinite yield in the Output.
- MoneyCount must be a child of MoneyDisplay - the script sets its .Text.
- Do NOT create the panels yourself (ShopPanel, UniformsPanel, AnimationsPanel)
  or the HideUIButton - the script creates those on first use.
- The panels are created centered on screen and are draggable from their title
  bar; everything in them comes from AssetConfig.
- On the server side, RemoteEvents (EquipUniform, EquipAccessory, BuyItem,
  BuyResult, RedeemCode, RedeemResult) are created by Remotes.luau in
  src/shared - you don't add those by hand either.

Then: rojo serve default.project.json, connect from the Rojo plugin, playtest.