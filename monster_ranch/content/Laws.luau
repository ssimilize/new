--!strict
--[[
	Laws: every formula of the game that more than one part of it uses. Server, client and tests read the same
	lines, so what the ruler promises is what the flight does. The numbers were tuned in the design's simulator
	(design/fathom); change one here only together with the text there.

	Words: `eaten` = stars a pet has eaten, `rank` = her star rank, `place` = 1 to 9 for the worlds and 10, 11, ...
	for the zones of the Deep Sky, `z` = the same as a running number: 0 on the ground, 1 at the floor of the
	second world, 8.5 halfway up the Moon (counted in tenfolds, not metres).
]]

local Dreams = require(script.Parent.Dreams)
local Worlds = require(script.Parent.Worlds)

local Laws = {}

Laws.WORLDS = #Worlds.List
Laws.LAST_PLACE = 200 -- numbers stay finite here
Laws.NEWBORN_KG = 20
Laws.PLAYER_KG = 40
Laws.CREW_KG = 5 -- a feather scarf: whatever the pet weighs
Laws.METRES = 50 -- one jumper as heavy as everything in the air
Laws.MAX_RINGS = 25 -- rings that push at the top
Laws.RING_PUSH = 0.01

-- ─── Weight ──────────────────────────────────────────────────────────────────────────

local HUNGER = 160
local GROWTH = 0.75

-- What a pet weighs. Each star rank makes every star count four times.
function Laws.kg(eaten: number, rank: number?): number
	return Laws.NEWBORN_KG * (1 + eaten * 4 ^ (rank or 0) / HUNGER) ^ GROWTH
end

-- The stars that make a pet weigh `kg` (the other way round).
function Laws.eatenFor(kg: number, rank: number?): number
	return math.max(0, ((kg / Laws.NEWBORN_KG) ^ (1 / GROWTH) - 1) * HUNGER / 4 ^ (rank or 0))
end

Laws.FORMS = {
	{ id = "baby", name = "Baby", kg = 0 },
	{ id = "teen", name = "Teen", kg = 100 },
	{ id = "adult", name = "Adult", kg = 1000 },
	{ id = "mega", name = "Mega", kg = 10000 },
}

-- 1 to 4: baby, teen, adult, mega. It is also the strength of the pet's trick.
function Laws.form(kg: number): number
	local form = 1
	for index, row in Laws.FORMS do
		if kg >= row.kg then
			form = index
		end
	end
	return form
end

-- From this weight on a pet can leave for the stars, if the other jumpers can lift her.
function Laws.starReadyKg(rank: number): number
	return 100000 * 16 ^ rank
end

-- Height of the body in studs: 2 for a newborn, 34 at a hundred tonnes, then slowly on.
function Laws.bodyStuds(kg: number): number
	local huge = 100000
	local studs = 2 * (math.min(kg, huge) / Laws.NEWBORN_KG) ^ (1 / 3)
	return if kg > huge then studs * (kg / huge) ^ 0.08 else studs
end

-- ─── The jump ────────────────────────────────────────────────────────────────────────

Laws.GRADES = {
	{ id = "perfect", name = "Perfect", within = 0.07, bonus = 0.15 },
	{ id = "great", name = "Great", within = 0.15, bonus = 0.08 },
	{ id = "good", name = "Good", within = math.huge, bonus = 0 },
}

-- 1 = Perfect, 2 = Great, 3 = Good, for a tap this many seconds beside the landing.
function Laws.grade(offset: number): number
	for index, row in Laws.GRADES do
		if math.abs(offset) <= row.within + 1e-6 then
			return index
		end
	end
	return #Laws.GRADES
end

-- One grade per jumper; the average is the beat (1 to 1.15).
function Laws.beat(grades: { number }): number
	local sum = 0
	for _, grade in grades do
		local row = Laws.GRADES[grade]
		sum += if row then row.bonus else 0
	end
	return 1 + sum / math.max(1, #grades)
end

-- Metres before beat and rings: what the ruler on the ranch shows.
function Laws.ruler(jumpersKg: number, crew: number): number
	return Laws.METRES * jumpersKg / (Laws.PLAYER_KG + Laws.CREW_KG * crew)
end

-- `endless`: the sky rule No Ceiling, where every ring pushes.
function Laws.ringPush(rings: number, endless: boolean?): number
	return 1 + Laws.RING_PUSH * (if endless then rings else math.min(rings, Laws.MAX_RINGS))
end

-- The height a flight really reaches: this one opens worlds.
function Laws.height(jumpersKg: number, crew: number, beat: number, rings: number): number
	return Laws.ruler(jumpersKg, crew) * beat * Laws.ringPush(rings)
end

-- ─── The sky ─────────────────────────────────────────────────────────────────────────

local floors: { number } = {}
for index, world in Worlds.List do
	floors[index] = world.floor
end
local TOP = floors[#floors]

-- Metres where a world or zone begins.
function Laws.floor(place: number): number
	return floors[place] or TOP * 10 ^ (place - Laws.WORLDS)
end

-- 1 to 9 for the worlds, 10 and more for the Deep Sky.
function Laws.place(metres: number): number
	if metres >= TOP then
		local place = Laws.WORLDS + math.floor(math.log10(metres / TOP) + 1e-9)
		return math.min(place, Laws.LAST_PLACE)
	end
	local place = 1
	while floors[place + 1] <= metres do
		place += 1
	end
	return place
end

function Laws.z(metres: number): number
	if metres < floors[2] then
		return (math.max(metres, 0) / floors[2]) ^ 0.6
	end
	local place = Laws.place(metres)
	local low, high = Laws.floor(place), Laws.floor(place + 1)
	return place - 1 + math.min(1, math.log(metres / low) / math.log(high / low))
end

-- Metres at a z (the other way round).
function Laws.metres(z: number): number
	if z < 1 then
		return floors[2] * math.max(z, 0) ^ (1 / 0.6)
	end
	local place = math.floor(z) + 1
	local low, high = Laws.floor(place), Laws.floor(place + 1)
	return low * (high / low) ^ (z % 1)
end

-- What one star is worth in a world or zone.
function Laws.starValue(place: number): number
	local world = Worlds.List[place]
	return if world then world.star else Worlds.List[Laws.WORLDS].star * 6 ^ (place - Laws.WORLDS)
end

-- Number of the Deep Sky zone, or 0 in a world.
function Laws.zone(place: number): number
	return math.max(0, place - Laws.WORLDS)
end

-- The world whose art stands here. Zones walk through all nine, one step a zone.
function Laws.art(place: number): number
	return if place <= Laws.WORLDS then place else (place - Laws.WORLDS - 1) % Laws.WORLDS + 1
end

-- The row whose art stands at a place today: its own world, or the dream it wears (content/Dreams). `day` = ctx:Day(), for
-- everybody the same; `highest` = the highest place this player has opened. Without a day: always its own.
-- A dream is worn on one of the first floors and on the highest open one, never where the player has not been: a new world
-- is met as itself. High in the Deep Sky, after the nine worlds have passed once, every third zone wears one for good.
function Laws.look(place: number, day: number?, highest: number?): Worlds.World
	local dream, floor = Dreams.of(day)
	if dream and place > 1 then
		if place <= (highest or 1) and (place == floor or place == highest) then
			return dream :: any
		end
		local zone = place - Laws.WORLDS
		if zone > Laws.WORLDS and zone % 3 == 2 then
			return Dreams.List[zone // 3 % #Dreams.List + 1] :: any
		end
	end
	return Worlds.List[Laws.art(place)]
end

-- ─── Time ────────────────────────────────────────────────────────────────────────────
-- The music counts 120 beats a minute from the moment of the launch. Climbs and dives last whole bars and the
-- floors of the worlds break on a beat, so the ring in the hole, the crash and the new song are one moment.

Laws.BEAT = 0.5 -- seconds
Laws.BAR = 2
Laws.WARP = 4 -- seconds in which a flight above eight worlds passes everything below its top four

local function bars(seconds: number): number
	return math.floor(seconds / Laws.BAR + 0.5) * Laws.BAR
end

function Laws.climbSeconds(z: number): number
	return bars(12 + 1.5 * math.min(z, 9))
end

function Laws.diveSeconds(z: number): number
	return bars(math.min(16, 8 + 0.9 * z))
end

local CURVE = 2.2 -- quick at first, slow at the top

-- One climb: knots of its clock. `raw` runs along the plain curve; between the knots the clock is stretched a
-- little so that every floor comes on its beat.
type Climb = {
	top: number,
	seconds: number,
	at: { number }, -- share of the time ...
	raw: { number }, -- ... at which the plain curve stands at this share
	slope: { number },
	floors: { { place: number, t: number } },
}

local function plain(x: number, top: number, warp: number): number
	if warp == 0 then
		return top * (1 - (1 - x) ^ CURVE)
	end
	local low = top - 4
	if x < warp then
		-- Off with a jerk, through everything at once, and out of the warp at the speed of the rest.
		local s, off = x / warp, 0.4
		local on = math.min(3, 4 * CURVE / (1 - warp) * warp / low)
		return low * (((off + on - 2) * s + 3 - 2 * off - on) * s + off) * s
	end
	return low + 4 * (1 - (1 - (x - warp) / (1 - warp)) ^ CURVE)
end

local climbs: { [number]: Climb } = {}
local kept = 0

local function climbTo(top: number, fixed: number?): Climb
	local key = if fixed then top + fixed * 1000 else top
	local known = climbs[key]
	if known then
		return known
	end
	local seconds = fixed or Laws.climbSeconds(top)
	local warp = if top > 8 then Laws.WARP / seconds else 0
	local low = if warp > 0 then top - 4 else 0
	local at, raw = { 0 }, { 0 }
	local floors = {}
	if warp > 0 then
		table.insert(at, warp)
		table.insert(raw, warp)
	end
	for floor = math.floor(low) + 1, math.ceil(top) - 1 do
		local share = (floor - low) / (top - low)
		local x = warp + (1 - warp) * (1 - (1 - share) ^ (1 / CURVE))
		local t = math.floor(x * seconds / Laws.BEAT + 0.5) * Laws.BEAT
		-- Two floors on one beat, or one on the first or last: only a flight that just touches it.
		if t / seconds - at[#at] > 0.2 / seconds and seconds - t > 0.2 then
			table.insert(at, t / seconds)
			table.insert(raw, x)
			table.insert(floors, { place = floor + 1, t = t })
		end
	end
	table.insert(at, 1)
	table.insert(raw, 1)

	-- Slopes that never turn back (Fritsch and Carlson).
	local count = #at
	local step, slope = {}, table.create(count, 1)
	for index = 1, count - 1 do
		step[index] = (raw[index + 1] - raw[index]) / (at[index + 1] - at[index])
	end
	slope[1], slope[count] = step[1], step[count - 1]
	for index = 2, count - 1 do
		slope[index] = 2 * step[index - 1] * step[index] / (step[index - 1] + step[index])
	end

	local climb = { top = top, seconds = seconds, at = at, raw = raw, slope = slope, floors = floors }
	if kept >= 64 then
		table.clear(climbs)
		kept = 0
	end
	climbs[key] = climb
	kept += 1
	return climb
end

-- Where a climb to `top` is after the share `u` (0 to 1) of its time, as z. `seconds` only for a climb that lasts
-- longer or shorter than the law says (a script, the weekly course, No Ceiling).
function Laws.climbAt(u: number, top: number, seconds: number?): number
	u = math.clamp(u, 0, 1)
	if top <= 0 or u <= 0 then
		return 0
	elseif u >= 1 then
		return top
	end
	local climb = climbTo(top, seconds)
	local at, raw = climb.at, climb.raw
	local index = 1
	while at[index + 1] <= u do
		index += 1
	end
	local span = at[index + 1] - at[index]
	local s = (u - at[index]) / span
	local s2, s3 = s * s, s * s * s
	local x = raw[index] * (2 * s3 - 3 * s2 + 1)
		+ climb.slope[index] * span * (s3 - 2 * s2 + s)
		+ raw[index + 1] * (3 * s2 - 2 * s3)
		+ climb.slope[index + 1] * span * (s3 - s2)
	return plain(x, top, if top > 8 then Laws.WARP / climb.seconds else 0)
end

-- The floors a climb to `top` breaks through after its warp, in order: { place, t }, t always on a beat.
function Laws.crossings(top: number, seconds: number?): { { place: number, t: number } }
	return if top > 1 then climbTo(top, seconds).floors else {}
end

-- ─── The stack in studs ──────────────────────────────────────────────────────────────

Laws.FIRST_STUDS = 800 -- how high Toon Meadows is built
Laws.WORLD_STUDS = 600 -- and every world and zone above it

-- Studs above the ranch at a z.
function Laws.studs(z: number): number
	return if z < 1 then math.max(z, 0) * Laws.FIRST_STUDS else Laws.FIRST_STUDS + (z - 1) * Laws.WORLD_STUDS
end

function Laws.floorStuds(place: number): number
	return Laws.studs(place - 1)
end

return Laws
