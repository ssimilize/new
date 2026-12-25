--!strict
--[[
	Eve: what one sees of Suction Night before the first one is won (DAY14.md 6, second hole). From the day before it comes, somebody's hat hangs
	on the bell; and at dusk he is there himself, alone, a day too early: he hops for the hat, sucks at a workplace, and then he steps on
	something of her own that plays. Nothing is taken and nothing is paid. Pure; x and z are studs in the frame of the ranch.

	  Eve.on(unix, step, best) -> boolean           does the hat hang there for her?
	  Eve.comes(hour) -> boolean                    is it so late that he may come?
	  Eve.plan(pieces, act, pause?) -> plan         where he goes: { legs = { { what = "hop" | "suck" | "joke", way, stop, slot | nil } } }
	                                                Without a workplace he goes on; without a thing that plays the bell itself is the joke
	  Eve.at(plan, t) -> x, z, what | nil, leg      where he is t seconds after the gate; what = he stands there and does it. The joke has no end:
	                                                then he laughs and rolls away
	  Eve.long(plan) -> seconds until the joke
]]

local Opening = require(game:GetService("ReplicatedStorage").Content.Opening)
local HomeConfig = require(game:GetService("ReplicatedStorage").Systems.Home.Config)
local Things = require(game:GetService("ReplicatedStorage").Systems.Home.Things)
local Field = require(script.Parent.Field)
local Yard = require(script.Parent.Yard)

local Eve = {}

local PACE = 9 -- studs a second
local STAYS = { hop = 2.6, suck = 3.2 }
local ROW = Opening.ById.night
local STEP = (ROW.need :: any).step
local NEAR = 4 -- studs before the pole of the bell

function Eve.on(unix: number, step: number, best: number): boolean
	return best == 0 and step >= STEP and ROW.built and Opening.day(unix) >= ROW.day - 1
end

function Eve.comes(hour: number): boolean
	return hour >= 19.6 or hour < 4
end

local function apart(a: any, b: any): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

function Eve.plan(pieces: any, act: (string) -> string, pause: (() -> ())?): any
	local bx, bz = Field.bell(pieces)
	local gate = Field.gates(1)[1]
	local bell = { x = bx, z = bz, stop = NEAR }
	local list, work, joke = {}, nil :: any, nil :: any
	local slots = {}
	for slot in pieces do
		table.insert(slots, slot)
	end
	table.sort(slots)
	for _, slot in slots do
		local piece = pieces[slot]
		local thing = not piece.on and Things.get(piece.recipe)
		if thing then
			local wide = Things.wide(thing, piece.size) * 2
			local one = {
				slot = slot,
				x = piece.x,
				z = piece.z,
				size = piece.size,
				wide = wide,
				stop = wide / 2 + 1.2,
				far = apart(piece, bell),
			}
			table.insert(list, one)
			if thing.kind == "work" then
				work = if not work or one.far < work.far then one else work
			elseif act(piece.recipe) ~= "plain" then
				-- The mushroom she was given is the joke of the first night; else what stands nearest to the bell.
				one.far -= if string.find(piece.recipe, HomeConfig.FIRST_TOY, 1, true) then 1000 else 0
				joke = if not joke or one.far < joke.far then one else joke
			end
		end
	end
	local nest, town = HomeConfig.NEST, HomeConfig.TOWN
	table.insert(list, { x = nest.x, z = nest.z, size = 2, wide = nest.r * 2 })
	table.insert(list, { x = town.x, z = town.z, size = 1, wide = town.r * 2 })

	local legs, from = {}, gate
	local function go(what: string, to: any)
		local others = {}
		for _, one in list do
			if one ~= to then
				table.insert(others, one)
			end
		end
		local way =
			Yard.new({ bell = { x = to.x, z = to.z }, gates = { from }, things = others }, pause)[1].small
		local stop = math.min(to.stop, way.long)
		table.insert(legs, { what = what, way = way, stop = stop, slot = to.slot })
		local x, z = Yard.at(way, stop)
		from = { x = x, z = z }
	end
	go("hop", bell)
	if work then
		go("suck", work)
	end
	go("joke", joke or bell)
	return { gate = gate, legs = legs }
end

function Eve.at(plan: any, t: number): (number, number, string?, any)
	for _, leg in plan.legs do
		local walk = (leg.way.long - leg.stop) / PACE
		if t < walk then
			local x, z = Yard.at(leg.way, leg.way.long - t * PACE)
			return x, z, nil, leg
		end
		t -= walk
		local stays = (STAYS :: any)[leg.what]
		if not stays or t < stays then
			local x, z = Yard.at(leg.way, leg.stop)
			return x, z, leg.what, leg
		end
		t -= stays
	end
	error("the last leg has no end")
end

function Eve.long(plan: any): number
	local all = 0
	for _, leg in plan.legs do
		all += (leg.way.long - leg.stop) / PACE + ((STAYS :: any)[leg.what] or 0)
	end
	return all
end

return Eve
