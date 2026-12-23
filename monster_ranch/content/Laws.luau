--!strict
--[[
	Laws: every formula of the game that more than one part of it uses. Server, client and tests read the same
	lines, so what the ruler promises is what the flight does. The numbers were tuned in the design's simulator
	(design/fathom); change one here only together with the text there.

	Words: `eaten` = stars a pet has eaten, `rank` = her star rank, `place` = 1 to 9 for the worlds and 10, 11, ...
	for the zones of the Deep Sky, `z` = the same as a running number: 0 on the ground, 1 at the floor of the
	second world, 8.5 halfway up the Moon (counted in tenfolds, not metres).
]]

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

local HUNGER = 64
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
	return if world then world.star else Worlds.List[Laws.WORLDS].star * 6.5 ^ (place - Laws.WORLDS)
end

-- Number of the Deep Sky zone, or 0 in a world.
function Laws.zone(place: number): number
	return math.max(0, place - Laws.WORLDS)
end

-- The world whose art stands here. Zones walk through all nine, one step a zone.
function Laws.art(place: number): number
	return if place <= Laws.WORLDS then place else (place - Laws.WORLDS - 1) % Laws.WORLDS + 1
end

-- ─── Time ────────────────────────────────────────────────────────────────────────────

Laws.WARP = 3 -- seconds in which a flight above eight worlds passes everything below its top four

function Laws.climbSeconds(z: number): number
	return 12 + 1.5 * math.min(z, 9)
end

function Laws.diveSeconds(z: number): number
	return math.min(16, 8 + 0.9 * z)
end

-- Where a climb to `top` is after the share `u` (0 to 1) of its time, as z. Quick at first, slow at the top.
function Laws.climbAt(u: number, top: number): number
	u = math.clamp(u, 0, 1)
	if top <= 8 then
		return top * (1 - (1 - u) ^ 2.2)
	end
	local warp = Laws.WARP / Laws.climbSeconds(top)
	local low = top - 4
	if u < warp then
		-- Off with a jerk, through everything at once, and out of the warp at the speed of the rest.
		local x, off = u / warp, 0.4
		local on = math.min(3, 4 * 2.2 / (1 - warp) * warp / low)
		return low * (((off + on - 2) * x + 3 - 2 * off - on) * x + off) * x
	end
	return low + 4 * (1 - (1 - (u - warp) / (1 - warp)) ^ 2.2)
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
