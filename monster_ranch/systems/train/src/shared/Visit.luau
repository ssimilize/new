--!strict
--[[
	Visit: when he comes, and what the server and every client reckon from one row.

		Visit.due(now) -> at, n                         after every fifth gong, the how manieth
		Visit.new(at, n, land, seed, keys) -> now       global.Train.now:
		    { at, n, land, seed, run, phase = "rides" | "popped" | "away", since, lights, taken = { [key] = s at which it is drawn in },
		      got = { [key] = unix it was }, inside = false | the wagons (Plan), place = where he stood when he popped }
		Visit.wants(see, now, lights) -> to, tau        how fast he would like to go, with so many lights on the rails
		Visit.order(way, houses) -> { [key] = s }       which house is drawn in where: houses = { { key, x, z } }
		Visit.place(see, now, part) -> CFrame           a place of the train, studs behind the middle of the engine
		Visit.leaves(see, now) -> boolean               he is just before his tunnel, and it is time
]]

local Config = require(script.Parent.Config)
local Run = require(script.Parent.Run)
local Way = require(script.Parent.Way)

local Visit = {}

function Visit.due(now: number): (number, number)
	local n = math.ceil((now - Config.FIRST) / Config.EVERY)
	return n * Config.EVERY + Config.FIRST, n
end

function Visit.new(at: number, n: number, land: string, seed: number, taken: { [string]: number }): any
	local way = Way.of(land)
	return {
		at = at,
		n = n,
		land = land,
		seed = seed,
		phase = "rides",
		since = at,
		lights = 0,
		run = { at = at, s = way.door, v = Config.FAST, to = Config.FAST, tau = Config.TAKES },
		taken = taken,
		got = {},
		inside = false,
	}
end

function Visit.order(way: any, houses: { any }): { [string]: number }
	local list = {}
	for _, house in houses do
		local s = way:Near(house.x, house.z)
		table.insert(list, { key = house.key, far = way:Ahead(way.door, s) })
	end
	table.sort(list, function(a, b)
		return if a.far ~= b.far then a.far < b.far else a.key < b.key
	end)
	local taken = {}
	local middle = Config.BEFORE - 6
	for i, house in list do
		taken[house.key] = way.door + middle + (i - (#list + 1) / 2) * Config.SWALLOW
	end
	return taken
end

function Visit.wants(see: any, now: number, lights: number): (number, number)
	local s, v = Run.at(see.run, now)
	local most = Config.FAST
	local first, last = math.huge, -math.huge
	for _, at in see.taken do
		first, last = math.min(first, at), math.max(last, at)
	end
	if s > first - 60 and s < last + 25 and see.at + 200 > now then
		most = Config.SLOW
	end
	local to = Run.speed(lights, most)
	return to, if to < v then Config.GIVES else Config.TAKES
end

function Visit.place(see: any, now: number, part: number): CFrame
	return Way.of(see.land):At(Run.at(see.run, now) - part)
end

function Visit.leaves(see: any, now: number): boolean
	if now < see.at + Config.LONG then
		return false
	end
	local way = Way.of(see.land)
	return way:Ahead(Run.at(see.run, now) % way.long, way.door) < 40 -- in he goes, in the seconds of `away`
end

return Visit
