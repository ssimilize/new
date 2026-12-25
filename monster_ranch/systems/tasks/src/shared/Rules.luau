--[[
	Tasks: pure rules, the same on both sides (the client moves scales, flowers and lamps by them before the server has said a word).

	  Rules.point(point, bodies, casts) -> share 0..1, lights       how far it is; 1 = right. bodies = { { x, z, size, wild? } }
	      casts = { { x, z, power } } that still count; x, z are studs from the middle of the problem
	  Rules.state(problem, bodies, casts) -> right, { share }, { lights }
	  Rules.day(now) -> game day, for what pays once a day
	  Rules.egg(land, now) -> task | nil     in which mouse hole of this land a lost egg lies on this real day
	  Rules.world(spot) -> { x, z }     spot = { land, x, z }
	  Rules.two(land?) -> { place }     the games for two (Config two = true): a pin on the map when a friend is here
	  Rules.places() -> { place }       all rows of Config.PLACES, in the world, each with its land and world = the row of content/Lands
	  Rules.spot(place, day) -> n | nil      where it stands on this game day, of the spots it has (never two days in the same one); nil: always there
	  Rules.move(place, n)              from now on it stands there: x, z, turn of its row, and place.spot = n
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

local Rules = {}

local function near(point: any, body: any): boolean
	local reach = point.reach + Big.SIZES[(body.size or 0) + 1].studs * 0.3 -- a big one stands on more than its middle
	return (body.x - point.x) ^ 2 + (body.z - point.z) ^ 2 <= reach * reach
end

local function struck(point: any, casts: { any }): boolean
	for _, cast in casts do
		if point.power == true or table.find(point.power, cast.power) then
			if (cast.x - point.x) ^ 2 + (cast.z - point.z) ^ 2 <= (point.reach + (cast.reach or 0)) ^ 2 then
				return true
			end
		end
	end
	return false
end

function Rules.point(point: any, bodies: { any }, casts: { any }): (number, number)
	local lights, wild, biggest, right, there = 0, 0, -1, false, false
	for _, body in bodies do
		if near(point, body) then
			if body.wild then
				wild += 1
			end
			there = true
			lights += Big.cost(body.size)
			biggest = math.max(biggest, body.size)
			right = right
				or body.size == point.size
				or point.least ~= nil and body.size >= point.least
				or point.most ~= nil and body.size <= point.most
		end
	end
	if point.power and struck(point, casts) then
		return 1, lights
	elseif point.wild then
		return math.min(1, wild / point.wild), lights
	elseif point.lights then
		if point.exact and lights > point.lights then
			return 0.5, lights
		end
		return math.min(1, lights / point.lights), lights
	elseif point.size then
		return if right then 1 elseif biggest < 0 then 0 else 0.5, lights
	elseif point.least then
		return if right then 1 else math.max(0, biggest) / (point.least + 1), lights
	elseif point.most then
		return if right then 1 else 0, lights
	elseif point.power then
		return 0, lights
	end
	return if there then 1 else 0, lights
end

function Rules.state(problem: any, bodies: { any }, casts: { any }): (boolean, { number }, { number })
	local shares, weights, right = {}, {}, true
	for index, point in problem.points do
		shares[index], weights[index] = Rules.point(point, bodies, casts)
		right = right and shares[index] >= 1
	end
	if problem.same then
		right = weights[1] > 0
		for index, weight in weights do
			right = right and weight == weights[1]
			shares[index] = if weight > 0 then 1 else 0
		end
	end
	return right, shares, weights
end

function Rules.places(): { any }
	local list = {}
	for land, rows in Config.PLACES do
		if not Lands.open(land) then
			continue
		end
		local world = Lands.ById[land]
		local function shift(points: any): any
			local out = {}
			for n, point in points do
				out[n] = { point[1] + world.x, point[2] + world.z }
			end
			return out
		end
		for _, row in rows do
			local place = table.clone(row) :: any
			place.land, place.world, place.x, place.z = land, world, row.x + world.x, row.z + world.z
			place.way = row.way and shift(row.way)
			place.beds = row.beds and shift(row.beds)
			place.out = row.out and shift({ row.out })[1]
			place.bath = row.bath
				and { row.bath[1] + world.x, row.bath[2] + world.z, row.bath[3], row.bath[4] }
			if row.spots then
				place.all = { { x = place.x, z = place.z, turn = row.turn } }
				for _, spot in row.spots do
					table.insert(place.all, { x = spot[1] + world.x, z = spot[2] + world.z, turn = spot[3] })
				end
			end
			table.insert(list, place)
		end
	end
	return list
end

function Rules.spot(place: any, day: number): number?
	return place.all and 1 + (day + Rng.seed("spot", place.id) % 97) % #place.all
end

function Rules.move(place: any, n: number)
	local spot = place.all[n]
	place.spot, place.x, place.z, place.turn = n, spot.x, spot.z, spot.turn
end

-- { land, x, z } from the middle of its land -> the same place in the world.
function Rules.world(spot: any): { x: number, z: number }
	local land = Lands.ById[spot.land]
	return { x = land.x + spot.x, z = land.z + spot.z }
end

function Rules.day(now: number): number
	return math.floor(now / Lands.DAY)
end

function Rules.egg(land: string, now: number): string?
	local holes = {}
	for _, row in Config.PLACES[land] or {} do
		if row.kind == "hole" and not row.later then
			table.insert(holes, row.id)
		end
	end
	return if #holes > 0
		then holes[1 + math.floor(Rng.new(Rng.seed("egg", land, Calendar.day(now))):Next() * #holes)]
		else nil
end

function Rules.two(land: string?): { any }
	local list = {}
	for _, place in Rules.places() do
		if Config.KINDS[place.kind].two and (not land or place.land == land) then
			table.insert(list, place)
		end
	end
	return list
end

return Rules
