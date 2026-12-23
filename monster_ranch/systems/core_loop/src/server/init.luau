--!strict
-- Core Loop, server side: owns every player's state, earns once a second, takes buy requests.
-- State reaches the client as player attributes (Coins, CoinRate, Upgrade_<id>).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bin = require(ReplicatedStorage.Packages.Bin)
local Core = require(ReplicatedStorage.Systems.CoreLoop.Core)
local Upgrades = require(ReplicatedStorage.Content.Upgrades)

local TICK = 1

local bin = Bin.new()
local states: { [Player]: Core.State } = {}

local function publish(player: Player, state: Core.State)
	player:SetAttribute("Coins", math.floor(state.coins))
	player:SetAttribute("CoinRate", Core.rate(Upgrades, state.levels))
	for id, level in state.levels do
		player:SetAttribute("Upgrade_" .. id, level)
	end
end

local function join(player: Player)
	local state = Core.newState()
	states[player] = state
	publish(player, state)
end

local system = { name = "CoreLoop" }

function system.init(_ctx: any)
	assert(Core.validate(Upgrades))
	local remote = bin:add(Instance.new("RemoteEvent"))
	remote.Name = "BuyUpgrade"
	remote.Parent = ReplicatedStorage.Systems.CoreLoop
	bin:add(remote.OnServerEvent:Connect(function(player: Player, id: unknown)
		local state = states[player]
		if state and type(id) == "string" and Core.buy(state, Upgrades, id) then
			publish(player, state)
		end
	end))
end

function system.start(_ctx: any)
	bin:add(Players.PlayerAdded:Connect(join))
	bin:add(Players.PlayerRemoving:Connect(function(player: Player)
		states[player] = nil
	end))
	for _, player in Players:GetPlayers() do
		join(player)
	end
	bin:add(task.spawn(function()
		while true do
			local dt = task.wait(TICK)
			for player, state in states do
				Core.tick(state, Upgrades, dt)
				publish(player, state)
			end
		end
	end))
end

return system
