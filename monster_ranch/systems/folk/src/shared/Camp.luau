--!strict
--[[
	Camp: one fire a day in every land, and around it the real team of somebody who has gone home. It fights as she does. Pure.

		Camp.row(team, habit) -> row | nil        what goes onto the shelf: three bodies and 68 numbers, no name and no user id. nil: she
		                                          has not fought enough yet for anybody to know her by it, or has no three
		Camp.good(anything) -> row | nil          what comes back from the shelf, only if every bit of it is known here
		Camp.band(pool) -> 0..2                   how strong she is           Camp.of(land) -> 0..2     what this land wants
		Camp.made(land, day, again?) -> row       somebody made up, as long as the shelf is empty; the same everywhere
		Camp.up(n) -> 0..                         how much stronger the n-th team in a row is        Camp.band_of(land, n) -> 0..2
		Camp.coat(land, day) -> coat id           the weather in the jar beside the fire
		Camp.seat(camp, n) -> x, z                where the n-th of the three sits
		Camp.places(land, day) -> { { x, z, turn } }      beside the roads, free of everything the page names; the first one is the best
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config).CAMP
local Rules = require(script.Parent.Rules)

export type Body = { line: string, stuff: string, coat: string? }
export type Row = { team: { Body }, habit: { number }? }

local Camp = {}
local NUMBERS, HIGH = 68, 64

local order: { [string]: number } = {}
local stuffs: { [string]: boolean } = {}
for index, land in Lands.List do
	order[land.id] = index
	stuffs[land.stuff] = true
end
local coats: { [string]: boolean } = {}
for _, coat in Coats.List do
	coats[coat.id] = true
end

local function hash(...: any): number
	return Rng.hash(table.concat({ ... }, "|"))
end

function Camp.good(what: any): Row?
	if type(what) ~= "table" or type(what.team) ~= "table" or type(what.habit) ~= "table" then
		return nil
	end
	local team: { Body } = {}
	for index = 1, 3 do
		local one = what.team[index]
		if type(one) ~= "table" or not Lines.ById[one.line] or not stuffs[one.stuff] then
			return nil
		end
		team[index] = {
			line = one.line,
			stuff = one.stuff,
			coat = if type(one.coat) == "string" and coats[one.coat] then one.coat else nil,
		}
	end
	local habit = {}
	for index = 1, NUMBERS do
		local n = what.habit[index]
		if type(n) ~= "number" or n ~= n then
			return nil
		end
		habit[index] = math.clamp(math.round(n), 0, HIGH)
	end
	return { team = team, habit = habit }
end

function Camp.row(team: { any }, habit: { number }): Row?
	local sum = 0
	for _, n in habit do
		sum += n
	end
	return if #team >= 3 and sum >= Config.KNOWN then Camp.good({ team = team, habit = habit }) else nil
end

function Camp.band(pool: number): number
	return if pool >= 8 then 2 elseif pool >= 4 then 1 else 0
end

function Camp.of(land: string): number
	return (order[land] - 1) // 3
end

-- The n-th in a row: each third one is a band stronger.
function Camp.up(n: number): number
	return n // Config.EACH
end

function Camp.band_of(land: string, n: number): number
	return math.min(2, Camp.of(land) + Camp.up(n))
end

function Camp.made(land: string, day: number, again: any?): Row
	local list: { Body } = {}
	for _, home in Lands.List do
		for _, line in Lines.List do
			if Lands.open(home.id) and line.world == home.id and line.rarity < 4 then
				table.insert(list, { line = line.id, stuff = home.stuff })
			end
		end
	end
	local team = {}
	for n = 1, 3 do
		team[n] = table.remove(
			list,
			(if again then hash("camp", land, day, n, again) else hash("camp", land, day, n)) % #list + 1
		) :: Body
	end
	return { team = team }
end

function Camp.coat(land: string, day: number): string
	return Coats.List[hash("jar", land, day) % #Coats.List + 1].id
end

local function clear(roads: { Rules.Path }, x: number, z: number): boolean
	for _, road in roads do
		for index = 2, #road.points do
			local a, b = road.points[index - 1], road.points[index]
			local dx, dz = b[1] - a[1], b[2] - a[2]
			local u = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / math.max(1, dx * dx + dz * dz), 0, 1)
			if (a[1] + dx * u - x) ^ 2 + (a[2] + dz * u - z) ^ 2 < Config.ROAD ^ 2 then
				return false
			end
		end
	end
	return true
end

function Camp.places(land: string, day: number): { { x: number, z: number, turn: number } }
	local Spots = require((ReplicatedStorage :: any).Systems.Land.Spots) :: any
	local roads, home, list = Rules.roads(land), Lands.ById[land], {}
	for try = 1, Config.TRIES do
		local seed = hash("place", land, day, try)
		local road = roads[seed % #roads + 1]
		local x, z, dx, dz = Rules.along(road, (seed // 97 % 1000) / 1000 * road.long)
		local side = if seed // 7 % 2 == 0 then 1 else -1
		x, z = math.round(x - dz * side * Config.BESIDE), math.round(z + dx * side * Config.BESIDE)
		if
			math.max(math.abs(x - home.x), math.abs(z - home.z)) < Config.INSIDE
			and clear(roads, x, z)
			and not Spots.near(land, x, z, Config.ROOM)
		then
			-- Its open side looks at the road.
			local turn = math.round(math.deg(math.atan2(dz * side, -dx * side)))
			table.insert(list, { x = x, z = z, turn = turn })
		end
	end
	return list
end

-- Where the n-th of the three sits: the first one across from the open side, the others to its left and right.
function Camp.seat(at: { x: number, z: number, turn: number }, n: number): (number, number)
	local a = math.rad(180 + at.turn + (if n == 1 then 0 elseif n == 2 then -1 else 1) * 78)
	return at.x + math.sin(a) * Config.SEAT, at.z + math.cos(a) * Config.SEAT
end

return Camp
