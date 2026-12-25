--[[
	Land, server: what of the Patchwork changes: weather, things that were pocketed, things a power has woken.

	Global    weather = { [land] = coat id | "clear" }, fronts = { [land] = { x, z, at } }, gone = { [key] = back }, awake = { [key] = { power, till } }

	API       everything of shared/Api: At, Height, Thing, Things, Spots, All ..; and
	  Land:Hour() -> 0..24                  Land:Weather(land) -> coat id | "clear"
	  Land:SetWeather(land, coat | "clear", seconds, from?)      a power or an event has called it; the sky's own changes wait so long.
	                                        from = { x, z }: there it begins, and its front runs over the land (shared/Front)
	  Land:WeatherAt(x, z) -> coat id | "clear"      what it is there now: that of a place with its own (Over), else clear until the front
	                                        has passed, then that of the land
	  Land:Over(name, fn(x, z) -> coat | "clear" | nil | false)      a place with a weather of its own (shared/Over); say it on both sides.
	                                        fn = nil: it is gone. Land:Weather(land) does not know of it
	  Land:Front(land) -> { x, z, at } | nil         how the weather came in; Front.reaches(land, front, x, z) says when it is there
	  Land:Pocket(key) -> recipe | nil, why     only a kitten-sized one that is there; it grows again after a minute.
	                                        Whether the player may and is near: the caller asks Mount (home does)
	  Land:Ready() -> boolean               the ground around the start carries (server/Writer makes it in slices)
	  Land:Stitch(player, n, why) -> n      what does not fit into a pocket, a pool or a jar becomes stitches on the hem of the folded land, in
	                                        her colour, seen by everybody on every server (server/Hem, shared/Hem)
	Hears     Powers.Cast
	Save      hem = { [land] = stitches of hers }, sewn = nil | { day, n }        Actions  Sew, Touch        Events  Stitched, Touched
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Air = require(ReplicatedStorage.Systems.Land.Air)
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Things = require(ReplicatedStorage.Systems.Land.Things)
local Tide = require(ReplicatedStorage.Systems.Land.Tide)
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Front = require(ReplicatedStorage.Systems.Land.Front)
local Over = require(ReplicatedStorage.Systems.Land.Over)
local Ebb = require(script.Ebb)
local Golden = require(script.Golden)
local Hem = require(script.Hem)
local Lost = require(script.Lost)
local Writer = require(script.Writer)

local Land = {
	Name = "Land",
	Dependencies = { "Big" },
	OptionalDependencies = { "Bag", "Home", "Mount" }, -- only for a finger that sews with stars
	Profile = {
		Version = 1,
		Default = function()
			return { hem = {} }
		end,
	},
}

local ctx, Big

require(ReplicatedStorage.Systems.Land.Api)(Land)

local ready = false
local called: { [string]: number } = {} -- [land] = until when somebody's weather stays
local own = Over.new()

function Land:Hour(): number
	return Ground.Hour(ctx:Exact())
end

function Land:Water(x: number, z: number): number
	return Tide.at(x, z, ctx:Exact())
end

function Land:Weather(land: string): string
	return ctx:Global().weather[land]
end

function Land:Pocket(key: string): (string?, string?)
	local row = Land:Thing(key)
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

local hem: any = nil

function Land:Stitch(player: any, n: number, why: string): number
	return hem:Stitch(player, n, why)
end

function Land:Ready(): boolean
	return ready
end

function Land:Front(land: string): any
	return ctx:Global().fronts[land]
end

function Land:Over(name: string, ask: Over.Ask?)
	own:Set(name, ask)
end

function Land:WeatherAt(x: number, z: number): string
	local coat = own:At(x, z)
	if coat then
		return coat
	end
	local land = Lands.at(x, z)
	local front = ctx:Global().fronts[land]
	if front and not Front.over(land, front, x, z, ctx:Exact()) then
		return "clear"
	end
	return ctx:Global().weather[land]
end

-- made: a power, a cloud or a Hill has called it. That comes in as a front also when the sky is like that already.
local function weather(land: string, now: string, made: boolean?, from: any?)
	local state = ctx:Global()
	if state.weather[land] == now and (not made or now == "clear") then
		return
	end
	state.weather[land] = now
	state.fronts[land] = if now == "clear"
		then nil
		elseif from then { x = from.x, z = from.z, at = ctx:Exact() }
		else Front.own(land, ctx:Exact())
	ctx:DirtyGlobal("fronts", land)
	ctx:DirtyGlobal("weather", land)
	ctx.Bus:Publish("Weather", nil, { land = land, weather = now })
end

-- The sky's own weather, the same on every server; what somebody has called stays until its time is over.
local function skies()
	for _, land in Lands.List do
		if not called[land.id] then
			weather(land.id, Air.weather(land.id, ctx:Exact()))
		end
	end
end

function Land:SetWeather(land: string, now: string, seconds: number, from: any?)
	assert(Lands.ById[land], "no such land")
	called[land] = ctx:Exact() + seconds
	weather(land, now, true, from)
end

function Land.Init(context)
	ctx = context
	Big = ctx:GetSystem("Big")
	local state = ctx:Global()
	state.weather, state.fronts, state.gone, state.awake = {}, {}, {}, {}
	for _, land in Lands.List do
		state.weather[land.id] = Air.weather(land.id, ctx:Exact())
	end
	Big:RegisterKind("t", {
		Look = function(key)
			local row = Land:Thing(key)
			if row and not state.gone[key] then
				return { natural = row.natural, cap = 3, owner = false, may = true, x = row.x, z = row.z }
			end
			return nil
		end,
	})
	ctx.Bus:Subscribe("Powers.Cast", function(player, cast)
		for _, key in cast.keys do
			if Land:Thing(key) and not state.gone[key] then
				state.awake[key] = { power = cast.power, till = ctx:Exact() + Config.AWAKE }
				ctx:DirtyGlobal("awake", key)
				ctx.Bus:Publish("Woken", player, { key = key, power = cast.power })
			end
		end
	end)
	ctx:Every(Config.WEATHER, skies)
	hem = Hem.new(ctx)
	ctx.Net:Handle("Sew", function(player, args)
		if not (ctx:HasSystem("Bag") and ctx:HasSystem("Home") and ctx:HasSystem("Mount")) then
			return { ok = false, why = "too far" }
		end
		return hem:Sew(player, args.n, {
			Bag = ctx:GetSystem("Bag"),
			Home = ctx:GetSystem("Home"),
			Mount = ctx:GetSystem("Mount"),
		})
	end)
	Golden.start(ctx, Land)
	local hour = math.floor(Land:Hour())
	local lost = Lost.new(ctx)
	lost:Step(ctx:Exact())
	ctx:Every(0.1, function() -- the dog of Toon: where he is counts for everybody's height
		Dog.set(ctx:Exact())
	end)
	ctx:Every(1, function()
		lost:Step(ctx:Exact())
		local now = ctx:Exact()
		hem:Step(now)
		for key, back in state.gone do
			if back <= now then
				state.gone[key] = nil
				ctx:DirtyGlobal("gone", key)
				ctx.Bus:Publish("Regrown", nil, { key = key })
			end
		end
		for land, till in called do
			if till <= now then
				called[land] = nil
				weather(land, Air.weather(land, now))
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

function Land.PlayerRemoving()
	if #ctx:Players() <= 1 then -- the last one turns off the light
		hem:Close()
	end
end

function Land.Start()
	local terrain = ctx.Services.Terrain
	if not terrain then -- a test: nothing to stand on is needed
		ready = true
		return
	end
	task.spawn(function()
		Writer.world(terrain, function()
			ready = true
			workspace:SetAttribute("LandReady", true)
		end)
		local ebb = Ebb.new(terrain) -- after the last square is made, or the writer would fill the basin again
		ctx:Every(0.1, function()
			ebb:Step(ctx:Exact())
		end)
		-- What stands in each land, read a little at a time: whoever asks first would wait for a tenth of a second otherwise.
		local began = os.clock()
		for _, land in Lands.List do
			Things.of(land.id, function()
				if os.clock() - began > Config.BUDGET / 4 then
					task.wait()
					began = os.clock()
				end
			end)
		end
	end)
end

return Land
