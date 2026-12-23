--[[
	Hero, client: everybody on the ranch is their hero. The characters of Roblox go on walking, unseen; the heroes stand on
	their feet (core/client/Hero/Walker). What each one wears says HeroStudio; without it everybody stays as Roblox has them.

	Hears     HeroStudio.Changed (userId, look)
	Asks      HeroStudio:Look(userId?)
	API       Hero:Of(userId?) -> walker?      the hero of a player who is here: .Hero:Face(...), :Pose("wave", 2)
	          Hero:Mine() -> hero?             mine, for a spec, a photo, a cheer
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Bin = require(ReplicatedStorage.Packages.Bin)

local System = { Name = "Hero" } :: any

local ctx: any
local walkers: { [Player]: any } = {}
local worn: { [Player]: any } = {}
local folder: Folder?

function System:Of(userId: number?): any
	for player, walker in walkers do
		if player.UserId == (userId or ctx.Player.UserId) then
			return walker
		end
	end
	return nil
end

function System:Mine(): any
	local walker = System:Of()
	return walker and walker.Hero
end

-- The same look has the same code, whatever table it comes in.
local function name(wears: any): any
	return wears.code or wears
end

local function look(player: Player): any
	local mine = player == ctx.Player
	return ctx:Get("HeroStudio"):Look(if mine then nil else player.UserId), mine
end

local function leave(player: Player)
	local walker = walkers[player]
	if walker then
		walkers[player], worn[player] = nil, nil
		walker:Destroy()
	end
end

local function come(player: Player, character: any)
	leave(player)
	local Hero = require(ctx.Player.PlayerScripts.Core.Hero) :: any
	local wears, mine = look(player)
	worn[player] = name(wears)
	walkers[player] = Hero.Walker({
		character = character,
		look = wears,
		own = mine,
		stage = ctx.Stage,
		parent = folder,
	})
end

local function meet(player: Player)
	local bin = ctx.Bin:Add(Bin.new())
	bin:Add(player.CharacterAdded:Connect(function(character)
		come(player, character)
	end))
	if player.Character then
		come(player, player.Character)
	end
end

function System.Init(context: any)
	ctx = context
end

-- The studio starts after this system, and may not be there at all.
local function begin()
	folder = ctx.Bin:Add(Instance.new("Folder"))
	folder.Name = "Heroes"
	folder.Parent = Workspace
	for _, player in Players:GetPlayers() do
		meet(player)
	end
	ctx.Bin:Add(Players.PlayerAdded:Connect(meet))
	ctx.Bin:Add(Players.PlayerRemoving:Connect(leave))
	ctx.Cue:Subscribe("HeroStudio.Changed", function(userId: number, wears: any)
		local walker = System:Of(userId)
		if walker then
			walker:Look(wears)
		end
	end)
	-- Of others the studio says nothing by itself: their look comes with their plot.
	ctx.Store:Watch("global.Ranch.plots", function()
		for player, walker in walkers do
			if player ~= ctx.Player then
				local wears = look(player)
				if name(wears) ~= worn[player] then
					worn[player] = name(wears)
					walker:Look(wears)
				end
			end
		end
	end)
end

function System.Start()
	local loaded = false
	ctx.Store:WhenReady(function()
		loaded = true
	end)
	ctx:OnStep(function(dt: number)
		if not folder then
			if loaded and ctx:Get("HeroStudio") then
				begin()
			end
			return
		end
		for player, walker in walkers do
			if player.Parent then
				walker:Step(dt)
			else
				leave(player)
			end
		end
	end, { name = "Walk" })
	ctx.Bin:Add(function()
		for player in table.clone(walkers) do
			leave(player)
		end
	end)
end

return System
