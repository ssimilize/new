--!strict
-- Core Loop, client side: shows the coins the server owns and sends buy requests. No game state here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bin = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Bin")) :: any
local coreLoop = ReplicatedStorage:WaitForChild("Systems"):WaitForChild("CoreLoop")
local Core = require(coreLoop:WaitForChild("Core")) :: any
local Upgrades = require(ReplicatedStorage:WaitForChild("Content"):WaitForChild("Upgrades")) :: any

local bin = Bin.new()
local system = { name = "CoreLoop" }

local function make(className: string, props: { [string]: any }, parent: Instance): any
	local inst = Instance.new(className)
	for k, v in props do
		(inst :: any)[k] = v
	end
	inst.Parent = parent
	return inst
end

function system.start(_ctx: any)
	local player = Players.LocalPlayer
	local remote = coreLoop:WaitForChild("BuyUpgrade") :: RemoteEvent
	local gui = bin:add(Instance.new("ScreenGui"))
	gui.Name = "CoreLoop"
	gui.ResetOnSpawn = false
	local frame = make("Frame", { Size = UDim2.fromOffset(240, 160), BackgroundTransparency = 0.3 }, gui)
	make("UIListLayout", { Padding = UDim.new(0, 4) }, frame)
	local label = make("TextLabel", { Size = UDim2.new(1, 0, 0, 30), TextScaled = true }, frame)
	local buttons: { [string]: TextButton } = {}
	for _, up in Upgrades.upgrades do
		local button = make("TextButton", { Size = UDim2.new(1, 0, 0, 30), TextScaled = true }, frame)
		bin:add(button.Activated:Connect(function()
			remote:FireServer(up.id)
		end))
		buttons[up.id] = button
	end

	local function refresh()
		label.Text = string.format(
			"%d coins (+%.1f/s)",
			player:GetAttribute("Coins") or 0,
			player:GetAttribute("CoinRate") or 0
		)
		for _, up in Upgrades.upgrades do
			local level = player:GetAttribute("Upgrade_" .. up.id) or 0
			buttons[up.id].Text = string.format("%s Lv %d: %d", up.name, level, Core.cost(up, level))
		end
	end
	bin:add(player.AttributeChanged:Connect(refresh))
	refresh()
	gui.Parent = player:WaitForChild("PlayerGui")
end

return system
