--[[
	Land, client: puts the things of the lands near by where they belong, in the size they have now.

	API       everything of shared/Ground: At, Height, Thing, Things, Spots, All; Land:Hour(), Land:Weather(land); and
	  Land:Root(key) -> instance | nil      Land:Near() -> { land id }
	Cues      Built (land), Dropped (land)
	Still to come: ground, seams, far view, sky, day and weather; only the land one stands in and its neighbours are built.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)

local Land = { Name = "Land", Dependencies = { "Big" } }

local ctx: any
local built: { [string]: { [string]: any } } = {} -- [land] = { [key] = instance }

for _, name in { "At", "Height", "Thing", "Things", "Spots", "All" } do
	Land[name] = function(_, ...)
		return Ground[name](...)
	end
end

function Land:Hour(): number
	return Ground.Hour(ctx:Now())
end

function Land:Weather(land: string): string
	return ctx.Store:Get("global.Land.weather." .. land) or "clear"
end

function Land:Near(): { string }
	local list = {}
	for land in built do
		table.insert(list, land)
	end
	return list
end

function Land:Root(key: string): any
	local row = Ground.Thing(key)
	return row and built[row.land] and built[row.land][key]
end

local function put(row: any)
	local things = built[row.land]
	if things[row.key] then
		ctx.World.Kit:Drop(things[row.key])
		things[row.key] = nil
	end
	if ctx.Store:Get("global.Land.gone." .. row.key) then
		return
	end
	local size = ctx:Get("Big"):Size(row.key, row.natural)
	local at = CFrame.new(row.x, Ground.Height(row.x, row.z), row.z) * CFrame.Angles(0, row.r, 0)
	local thing = ctx.World.Kit:Put(row.recipe, at, {
		scale = Rules.SIZES[size + 1].studs / Rules.SIZES[row.natural + 1].studs,
	})
	thing:SetAttribute("Body", row.key)
	things[row.key] = thing
end

local function look()
	local root = ctx.Player.Character and ctx.Player.Character:FindFirstChild("HumanoidRootPart")
	local at = if root then root.Position else Vector3.zero
	for _, land in Lands.List do
		local away = math.max(math.abs(land.x - at.X), math.abs(land.z - at.Z)) - Lands.SIDE / 2
		if away < Config.NEAR * 0.2 and not built[land.id] then
			built[land.id] = {}
			for _, row in Ground.All(land.id) do
				put(row)
			end
			ctx.Cue:Publish("Built", land.id)
			return -- one land a look
		elseif away > Config.NEAR * 0.3 and built[land.id] then
			for _, thing in built[land.id] do
				ctx.World.Kit:Drop(thing)
			end
			built[land.id] = nil
			ctx.Cue:Publish("Dropped", land.id)
		end
	end
end

local function again(key: string)
	local row = Ground.Thing(key)
	if row and built[row.land] then
		put(row)
	end
end

function Land.Init(context)
	ctx = context
	ctx.Cue:Subscribe("Big.Sized", again)
	local gone = {}
	ctx.Store:Watch("global.Land.gone", function(now)
		local was = gone
		gone = table.clone(now or {})
		for _, list in { was, gone } do
			for key in list do
				if (was[key] == nil) ~= (gone[key] == nil) then
					again(key)
				end
			end
		end
	end)
end

function Land.Start()
	ctx.Store:WhenReady(function()
		ctx:OnStep(look, { name = "Near", hz = 2 })
	end)
end

return Land
