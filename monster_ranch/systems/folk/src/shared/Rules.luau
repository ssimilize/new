--!strict
--[[
	Rules: what of the folk can be computed without a clock of one's own, the same on both sides.

		Rules.day(now) -> number                      game days since 1970; a Muchling has one sack a day
		Rules.road(land, who) -> path                 his road, no two of a land on the same one as long as there are enough: { points, long }
		Rules.walk(path, seconds) -> x, z, dx, dz, moves      where he is at this time, where he looks, whether he walks. He goes up and
		                                              down his road for ever: when the day of the land turns he simply walks on
		Rules.roads(land) -> { path }                 all of them        Rules.along(path, studs) -> x, z, dx, dz
		Rules.sack(who, land, day, opened) -> line, legend     who is in it: fixed from the morning on
		Rules.knots(pool) -> { 1 | 2 | 3 }            thread, rope, chain; never one that her lights cannot reach
		Rules.size(knot) -> 0..2                      whose teeth, pull, foot
		Rules.wriggles(now, grace?) -> boolean        does the sack wriggle now
		Rules.early(losses) -> seconds                how much earlier he shows his new body
		Rules.brain(row, wins) -> name                what he has learned
		Rules.back(champion, her) -> { word }         why he has something new to say, the most surprising first; words of Cast `back`
		                                              her = { size, line, wins, losses } : what she rides, how it went between them
		Rules.travels(champion, week) -> coat | nil   it is out on the roads this week: the weather its scarf shows, and gives in a jar
		Rules.cup(3 | 8, now, save, winners) -> nil | "date" | "day" | "winners" | "small_cups"      what this cup still waits for;
		                                              save = profile.Folk, winners = friends of hers who have won a ring
		Rules.square(land, spots) -> { x, z } | nil   where the lanterns of the cups stand; spots = Land:Spots(land, "square")
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Opening = require(ReplicatedStorage.Content.Opening)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

export type Path = { points: { { number } }, long: number, stops: number }

local Rules = {}

function Rules.day(now: number): number
	return now // Lands.DAY
end

local function pick(list: { any }, ...: any): any
	return list[Rng.hash(table.concat({ ... }, "|")) % #list + 1]
end

local roads: { [string]: { Path } } = {}
local function of(land: string): { Path }
	local list = roads[land]
	if list then
		return list
	end
	list = {}
	local Land = (ReplicatedStorage :: any).Systems.Land
	local Words, Pages = require(Land.Words) :: any, require(Land.Pages) :: any
	local home, page = Lands.ById[land], Pages[land]
	for _, road in if page then Words.roads(page.roads) else {} do
		-- Only what is a real way: long enough, and a road, not a rail in the air.
		if not (page.wide and page.wide[road.name] == 0) then
			local points, long = {}, 0
			for index, at in road.points do
				points[index] = { home.x + at[1], home.z + at[2], long }
				local after = road.points[index + 1]
				if after then
					long += math.sqrt((after[1] - at[1]) ^ 2 + (after[2] - at[2]) ^ 2)
				end
			end
			if long > 300 then
				table.insert(
					list,
					{ points = points, long = long, stops = math.max(2, math.floor(long / Config.STOPS)) }
				)
			end
		end
	end
	if #list == 0 then
		local points = { { home.x - 260, home.z + 90, 0 }, { home.x + 260, home.z + 90, 520 } }
		list[1] = { points = points, long = 520, stops = 3 }
	end
	roads[land] = list
	return list
end

Rules.roads = of

function Rules.road(land: string, who: string): Path
	local list, names = of(land), {}
	for name, one in (require(script.Parent.Cast) :: any).Muchlings do
		if one.land == land then
			table.insert(names, name)
		end
	end
	table.sort(names)
	return list[(Rng.hash("road|" .. land) + (table.find(names, who) or 0)) % #list + 1]
end

local function along(path: Path, far: number): (number, number, number, number)
	local points = path.points
	local low, high = 1, #points - 1
	while low < high do
		local middle = (low + high + 1) // 2
		if points[middle][3] <= far then
			low = middle
		else
			high = middle - 1
		end
	end
	local a, b = points[low], points[low + 1]
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local long = math.max(0.001, math.sqrt(dx * dx + dz * dz))
	local share = math.clamp((far - a[3]) / long, 0, 1)
	return a[1] + dx * share, a[2] + dz * share, dx / long, dz / long
end

Rules.along = along

-- To the end and back, with a rest at every stop.
function Rules.walk(path: Path, seconds: number): (number, number, number, number, boolean)
	local leg = path.long / path.stops
	local step = leg / Config.PACE + Config.REST
	local n = math.floor(seconds / step) % (path.stops * 2)
	local since = seconds % step
	local back = n >= path.stops
	local walked = math.min(leg, since * Config.PACE)
	local far = (if back then path.stops * 2 - n else n) * leg + (if back then -walked else walked)
	local x, z, dx, dz = along(path, math.clamp(far, 0, path.long))
	if back then
		dx, dz = -dx, -dz
	end
	return x, z, dx, dz, since * Config.PACE < leg
end

function Rules.sack(who: string, land: string, day: number, opened: number): (string, boolean)
	local legend = (opened + 1) % Config.LEGEND == 0
	local world = Lands.ById[land].id
	local list = {}
	for _, line in Lines.List do
		if line.world ~= world and (line.rarity == 4) == legend then
			table.insert(list, line.id)
		end
	end
	return pick(list, "sack", who, day), legend
end

-- Three that he has picked up on his way, each in the stuff of its own land; none of them is the one in the sack.
function Rules.team(
	who: string,
	land: string,
	day: number,
	opened: number
): { { line: string, stuff: string } }
	local inside = Rules.sack(who, land, day, opened)
	local list = {}
	for _, home in Lands.List do
		for _, line in Lines.List do
			if Lands.open(home.id) and line.world == home.id and line.rarity < 4 and line.id ~= inside then
				table.insert(list, { line = line.id, stuff = home.stuff })
			end
		end
	end
	local team = {}
	for n = 1, 3 do
		local at = Rng.hash("team|" .. who .. "|" .. day .. "|" .. n) % #list + 1
		table.insert(team, table.remove(list, at) :: any)
	end
	return team
end

function Rules.knots(pool: number): { number }
	return if pool >= 3 then { 1, 2, 3 } else { 1, 2, 1 }
end

function Rules.size(knot: number): number
	return knot - 1
end

function Rules.wriggles(now: number, grace: number?): boolean
	local g = grace or 0
	local phase = now % Config.WRIGGLE.every
	return phase < Config.WRIGGLE.long + g or phase > Config.WRIGGLE.every - g
end

function Rules.early(losses: number): number
	return math.min(Config.EARLIEST, losses * Config.EARLY)
end

function Rules.brain(row: any, wins: number): string
	return row.brains[math.min(wins + 1, #row.brains)]
end

function Rules.back(champion: any, her: any): { string }
	local list = {}
	if her.size == 3 then
		table.insert(list, "hill")
	end
	if her.line and table.find(champion.team, her.line) then
		table.insert(list, "family")
	end
	if (her.losses or 0) > 0 then
		table.insert(list, "lost")
	elseif (her.wins or 0) > 0 then
		table.insert(list, "beaten")
	end
	return list
end

function Rules.travels(champion: any, week: number): string?
	for _, one in Calendar.champions(week) do
		if one.land == champion.land and one.n == champion.n then
			return pick(Coats.List, "scarf", champion.land, champion.n, week).id
		end
	end
	return nil
end

function Rules.cup(lights: number, now: number, save: any, winners: number): string?
	local today = Calendar.day(now)
	return Opening.lacks(if lights == 3 then "small_cup" else "great_cup", now, {
		day = today - (save.since or today),
		winners = winners,
		small_cups = save.cup.small or 0,
	})
end

function Rules.square(_land: string, spots: { any }): any
	for _, spot in spots do
		if spot.id == "cups" then
			return spot
		end
	end
	return spots[1]
end

return Rules
