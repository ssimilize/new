--!strict
--[[
	Seesaw, the rules: when who leaps and lands, what the taps are worth, what a place costs, and what the ruler
	advises. The show on the phone and the check on the server read the same time table.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Config = require(script.Parent.Config)

export type Timetable = { leaps: { number }, landings: { number }, last: number }
export type Beat = { grades: { number }, beat: number, full: boolean }
export type Price = { stars: number, place: number }
export type Way = { kind: string, line: string?, stars: number?, rings: number?, n: number? }
export type Goal = { place: number, metres: number, ways: { Way } }

local Rules = {}

-- Seconds since the button, for jumpers with these falls.
function Rules.timetable(falls: { number }): Timetable
	local leaps, landings = {}, {}
	local leap = Config.RUN_UP
	for index, fall in falls do
		leaps[index] = leap
		landings[index] = leap + fall
		leap = landings[index] - Config.OVERLAP
	end
	return { leaps = leaps, landings = landings, last = landings[#landings] or Config.RUN_UP }
end

-- The landing a tap at second `at` belongs to: the nearest one without a tap, or nil.
function Rules.match(at: number, landings: { number }, used: { [number]: any }): number?
	local best, near = nil, Config.REACH + 1e-6
	for index, landing in landings do
		local off = math.abs(at - landing)
		if used[index] == nil and off <= near then
			best, near = index, off
		end
	end
	return best
end

-- `taps` = milliseconds beside each landing. A missing one is Good, one too many is dropped.
function Rules.judge(taps: { number }, count: number): Beat
	local grades = {}
	local full = count > 0
	for index = 1, count do
		local tap = taps[index]
		grades[index] = if tap then Laws.grade(tap / 1000) else #Laws.GRADES
		full = full and grades[index] == 1
	end
	return { grades = grades, beat = Laws.beat(grades), full = full }
end

-- Metres before the rings, in the five digits every course is built on.
function Rules.base(ruler: number, beat: number): number
	return tonumber(string.format("%.4e", math.max(1, ruler * beat))) :: number
end

function Rules.price(what: string, n: number): Price?
	return (if what == "place" then Config.PLACES else Config.SEATS)[n]
end

-- ─── The ruler ───────────────────────────────────────────────────────────────────────

export type Jumper = { line: string, eaten: number, rank: number }
export type Ranch = {
	open: number, -- highest open place
	places: number, -- that are bought
	jump: { Jumper },
	home: { Jumper }, -- everybody else
	crew: number, -- pets on the back
	jar: number,
}

-- Stars that make this pet so much heavier.
local function stars(pet: Jumper, more: number): number
	return math.ceil(Laws.eatenFor(Laws.kg(pet.eaten, pet.rank) + more, pet.rank) - pet.eaten)
end

-- The next world, and the one or two shortest ways to it, the best one first:
--   fly { rings }        a clean flight does it          alone { }          without the crew
--   place { n, stars }   one more jumper                 join { line }      a free place on the ramp
--   feed { line, stars } the pet that needs least
function Rules.goal(ranch: Ranch): Goal
	local place = ranch.open + 1
	local metres = Laws.floor(place)
	local kg = 0
	for _, pet in ranch.jump do
		kg += Laws.kg(pet.eaten, pet.rank)
	end
	local ruler = Laws.ruler(kg, ranch.crew)
	local ways: { Way } = {}

	-- Near enough for a clean flight?
	local rings = math.max(0, math.ceil((metres / math.max(ruler, 1) - 1) / Laws.RING_PUSH - 1e-6))
	if rings <= Config.NEAR_RINGS then
		table.insert(ways, { kind = "fly", rings = rings })
	elseif ranch.crew > 0 and Laws.ruler(kg, 0) >= metres then
		table.insert(ways, { kind = "alone" })
	end

	-- The heaviest pet that stays at home could jump as well.
	local other, most = nil, 0
	for _, pet in ranch.home do
		local weight = Laws.kg(pet.eaten, pet.rank)
		if weight > most then
			other, most = pet, weight
		end
	end
	if other and #ranch.jump < ranch.places then
		table.insert(ways, { kind = "join", line = other.line })
	elseif other then
		local price = Rules.price("place", ranch.places + 1)
		if price and price.place <= ranch.open then
			table.insert(ways, { kind = "place", n = ranch.places + 1, stars = price.stars })
		end
	end

	-- What the lightest meal is that lifts the ruler to the floor. A clean flight brings a tenth of it.
	local missing = metres / 1.1 * (Laws.PLAYER_KG + Laws.CREW_KG * ranch.crew) / Laws.METRES - kg
	if missing > 0 then
		local eater, least = nil, math.huge
		for _, pet in ranch.jump do
			local need = stars(pet, missing)
			if need < least then
				eater, least = pet, need
			end
		end
		if eater then
			table.insert(ways, { kind = "feed", line = eater.line, stars = least })
		end
	end

	-- A place for more stars than the meal costs is no shortcut.
	for index = #ways, 1, -1 do
		local way = ways[index]
		local meal = ways[#ways]
		if way.kind == "place" and meal.kind == "feed" and way.stars :: number > meal.stars :: number then
			table.remove(ways, index)
		end
	end
	while #ways > Config.WAYS do
		table.remove(ways)
	end
	return { place = place, metres = metres, ways = ways }
end

return Rules
