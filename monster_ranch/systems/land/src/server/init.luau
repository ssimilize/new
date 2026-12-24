--[[
	Land, server: what of the Patchwork changes: weather, things that were pocketed, things a power has woken.

	Global    weather = { [land] = coat id | "clear" }, gone = { [key] = back }, awake = { [key] = { power, till } }

	API       everything of shared/Ground: At, Height, Thing, Things, Spots, All; and
	  Land:Hour() -> 0..24                  Land:Weather(land) -> coat id | "clear"
	  Land:Pocket(key) -> recipe | nil, why     only a kitten-sized one that is there; it grows again after a minute.
	                                        Whether the player may and is near: the caller asks Mount (home does)
	Hears     Powers.Cast
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)

local Land = { Name = "Land", Dependencies = { "Big" } }

local ctx, Big

for _, name in { "At", "Height", "Thing", "Things", "Spots", "All" } do
	Land[name] = function(_, ...)
		return Ground[name](...)
	end
end

function Land:Hour(): number
	return Ground.Hour(ctx:Exact())
end

function Land:Weather(land: string): string
	return ctx:Global().weather[land]
end

function Land:Pocket(key: string): (string?, string?)
	local row = Ground.Thing(key)
	if not row or ctx:Global().gone[key] then
		return nil, "It is not there any more."
	elseif Big:Size(key) > 0 then
		return nil, "It must be as small as a kitten."
	end
	ctx:Global().gone[key] = ctx:Exact() + Config.REGROW
	ctx:DirtyGlobal("gone", key)
	Big:Forget(key)
	return row.recipe
end

local function weather(land: string, now: string)
	ctx:Global().weather[land] = now
	ctx:DirtyGlobal("weather", land)
	ctx.Bus:Publish("Weather", nil, { land = land, weather = now })
end

function Land.Init(context)
	ctx = context
	Big = ctx:GetSystem("Big")
	local state = ctx:Global()
	state.weather, state.gone, state.awake = {}, {}, {}
	for _, land in Lands.List do
		state.weather[land.id] = "clear"
	end
	Big:RegisterKind("t", {
		Look = function(key)
			local row = Ground.Thing(key)
			if row and not state.gone[key] then
				return { natural = row.natural, cap = 3, owner = false, may = true, x = row.x, z = row.z }
			end
			return nil
		end,
	})
	ctx.Bus:Subscribe("Powers.Cast", function(player, cast)
		for _, key in cast.keys do
			if Ground.Thing(key) and not state.gone[key] then
				state.awake[key] = { power = cast.power, till = ctx:Exact() + Config.AWAKE }
				ctx:DirtyGlobal("awake", key)
				ctx.Bus:Publish("Woken", player, { key = key, power = cast.power })
			end
		end
	end)
	ctx:Every(Config.WEATHER, function()
		local land = ctx.Rng:Pick(Lands.List).id
		weather(land, if ctx.Rng:Chance(0.4) then ctx.Rng:Pick(Coats.List).id else "clear")
	end)
	local hour = math.floor(Land:Hour())
	ctx:Every(1, function()
		local now = ctx:Exact()
		for key, back in state.gone do
			if back <= now then
				state.gone[key] = nil
				ctx:DirtyGlobal("gone", key)
				ctx.Bus:Publish("Regrown", nil, { key = key })
			end
		end
		for key, row in state.awake do
			if row.till <= now then
				state.awake[key] = nil
				ctx:DirtyGlobal("awake", key)
			end
		end
		if math.floor(Land:Hour()) ~= hour then
			hour = math.floor(Land:Hour())
			ctx.Bus:Publish("Hour", nil, { hour = hour })
		end
	end)
end

return Land
