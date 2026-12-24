--!native
--!optimize 2
--[[
	Seam: what is sewn over a border between two lands that are open. A border was forty studs of nothing; it is the hem of the world, and
	somebody has mended it for a very long time: patches of other cloth lie over it, each with a pattern, whip stitches as thick as an arm
	go around them, and what was lost while sewing lies beside it. The patches are painted into the ground, the rest are rows (Things.seams).

		Seam.patch(x, z) -> studs inside | below 0, slot, studs inside its pattern, slot of the pattern
		Seam.patches(seam) -> { { x, z, long, wide, turn, cloth } }          half as long and wide as it is; turn in radians
		Seam.hems(patch, every, put)        put(x, z, turn): along its rim, a stitch across it
		Seam.lost(seam) -> { { recipe, x, z, turn, scale, pitch?, up? } }
		Seam.REACH    studs from the border: no patch goes further
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Palette = require(script.Parent.Palette)

local abs, min, max, floor, cos, sin, sqrt =
	math.abs, math.min, math.max, math.floor, math.cos, math.sin, math.sqrt

local HALF = Lands.SIDE / 2
local EVERY = 138 -- studs between two patches
local ROUND = 6 -- of their corners

local Of = Palette.Of
local ROSE, SKY, CREAM, LILAC = Of.plush.cliff, Of.plush.bloom[3], Of.plush.road, Of.plush.patch
local GOLD, ORANGE, TEAL, WHITE, PINK =
	Of.painted.summer, Of.painted.autumn, Of.jelly.top, Of.fluff.top, Of.painted.patch
-- cloth, pattern, what the pattern is
local CLOTHS: { { any } } = {
	{ ROSE, CREAM, "dots" },
	{ SKY, WHITE, "stripes" },
	{ GOLD, ROSE, "heart" },
	{ LILAC, GOLD, "star" },
	{ TEAL, CREAM, "dots" },
	{ ORANGE, GOLD, "checks" },
	{ PINK, WHITE, "stripes" },
	{ SKY, GOLD, "star" },
	{ LILAC, PINK, "checks" },
	{ TEAL, WHITE, "heart" },
	{ CREAM, ROSE, "checks" },
}

local Seam = { REACH = 34 }

local made: { [string]: { any } } = {}

local function hash(a: number, b: number): number
	local n = sin(a * 127.1 + b * 311.7) * 43758.5453
	return n - floor(n)
end

function Seam.patches(seam: any): { any }
	local list = made[seam.id]
	if list then
		return list
	end
	list = {}
	local seed = seam.x * 0.013 + seam.z * 0.007
	for i = -4, 4 do
		if i ~= 0 then -- there the road goes through
			local a, b, c, d = hash(seed, i), hash(seed + 1.7, i), hash(seed + 3.1, i), hash(seed + 5.3, i)
			local along, across = i * EVERY + (a - 0.5) * 34, (b - 0.5) * 8
			table.insert(list, {
				x = seam.x + (if seam.along == "x" then along else across),
				z = seam.z + (if seam.along == "z" then along else across),
				long = 21 + 9 * c,
				wide = 21 + 4 * d,
				turn = (c - 0.5) * 0.5 + (if seam.along == "z" then math.pi / 2 else 0),
				cloth = CLOTHS[(i + 4 + floor(hash(seed, 9) * 11)) % #CLOTHS + 1],
			})
		end
	end
	made[seam.id] = list
	return list
end

-- Studs inside a square with round corners.
local function square(u: number, v: number, long: number, wide: number): number
	local a, b = abs(u) - long + ROUND, abs(v) - wide + ROUND
	return ROUND - sqrt(max(a, 0) ^ 2 + max(b, 0) ^ 2) - min(max(a, b), 0)
end

-- Studs inside the pattern; nothing smaller than eight, the ground is drawn on squares of four.
local PATTERN: { [string]: (number, number) -> number } = {
	dots = function(u, v)
		local row = floor(v / 14 + 0.5)
		local du = u + (if row % 2 == 0 then 0 else 8)
		du -= floor(du / 16 + 0.5) * 16
		return 4.7 - sqrt(du * du + (v - row * 14) ^ 2)
	end,
	stripes = function(u)
		return 4.2 - abs(u - floor(u / 17 + 0.5) * 17)
	end,
	checks = function(u, v)
		local a, b = 5 - abs(u - floor(u / 20 + 0.5) * 20), 5 - abs(v - floor(v / 20 + 0.5) * 20)
		return max(min(a, 9), min(b, 9))
	end,
	heart = function(u, v)
		local a = abs(u)
		v = -v - 1 -- its point looks to the border's right hand
		-- two round shoulders and a square on its tip
		return max(
			7.6 - sqrt((a - 6.2) ^ 2 + (v - 4.4) ^ 2),
			min(9.8 - (a * 0.707 + abs(v + 0.6) * 0.707), 14 - a)
		)
	end,
	star = function(u, v)
		local r = sqrt(u * u + v * v)
		local a = (math.atan2(u, -v) / (2 * math.pi) * 5) % 1
		local tip = abs(a - floor(a + 0.5)) * 2 -- 0 at a tip, 1 between two
		return 15.5 - 7.4 * tip ^ 0.8 - r
	end,
}

function Seam.patch(x: number, z: number): (number, number, number, number)
	local best, slot, inner, other = -1e9, 0, -1e9, 0
	for _, seam in Seam.near(x, z) do
		local d = if seam.along == "z" then abs(x - seam.x) else abs(z - seam.z)
		if d > Seam.REACH then
			continue
		end
		for _, patch in Seam.patches(seam) do
			local dx, dz = x - patch.x, z - patch.z
			if dx * dx + dz * dz < 44 * 44 then
				local c, s = cos(patch.turn), sin(patch.turn)
				local u, v = dx * c + dz * s, dz * c - dx * s
				local value = square(u, v, patch.long, patch.wide)
				if value > best then
					best, slot = value, patch.cloth[1]
					inner, other = min(PATTERN[patch.cloth[3]](u, v), value - 2.5), patch.cloth[2]
				end
			end
		end
	end
	return best, slot, inner, other
end

-- The borders beside a place: at most one along each way.
local byCell: { [number]: { any } } = {}
function Seam.near(x: number, z: number): { any }
	local east, south = floor(x / Lands.SIDE + 0.5), floor(z / Lands.SIDE + 0.5)
	local lx, lz = x - east * Lands.SIDE, z - south * Lands.SIDE
	local key = ((east + 5) * 100 + (south + 5) * 10 + (if lx > 0 then 1 else 0)) * 2
		+ (if lz > 0 then 1 else 0)
	local list = byCell[key]
	if not list then
		list = {}
		for _, seam in Lands.SEAMS do
			local sx, sz = seam.x - east * Lands.SIDE, seam.z - south * Lands.SIDE
			if
				seam.along == "z" and sz == 0 and sx == (if lx > 0 then HALF else -HALF)
				or seam.along == "x" and sx == 0 and sz == (if lz > 0 then HALF else -HALF)
			then
				table.insert(list, seam)
			end
		end
		byCell[key] = list
	end
	return if #list == 0 or not Lands.OPEN[Lands.at(x, z)] then {} else list
end

function Seam.hems(patch: any, every: number, put: (number, number, number) -> ())
	local c, s = cos(patch.turn), sin(patch.turn)
	local a, b = patch.long, patch.wide
	local function at(u: number, v: number, turn: number)
		put(patch.x + u * c - v * s, patch.z + u * s + v * c, turn)
	end
	for _, side in { -1, 1 } do
		local many = floor((2 * a - ROUND) / every + 0.5)
		for i = 1, many do
			at((i - 0.5) / many * (2 * a - ROUND) - a + ROUND / 2, side * b, -patch.turn + math.pi / 2)
		end
		many = floor((2 * b - ROUND) / every + 0.5)
		for i = 1, many do
			at(side * a, (i - 0.5) / many * (2 * b - ROUND) - b + ROUND / 2, -patch.turn)
		end
	end
end

-- Along the border, across it, recipe, turn, scale, pitch and roll in degrees, studs over the ground.
local LOST: { { { any } } } = {
	{
		{ -485, 4, "toon/lost_spool", 40, 1 },
		{ -346, -2, "toon/lost_pin", 76, 1 },
		{ -207, 6, "toon/lost_button", 20, 1, 24, 0, 3 },
		{ 207, 3, "toon/lost_tape", 90, 1 },
		{ 346, -5, "toon/lost_thimble", 60, 1 },
		{ 485, 5, "toon/lost_heart", -30, 1, 20, 0, 2.6 },
	},
	{
		{ -485, 5, "toon/lost_heart", 160, 1, 22, 0, 2.6 },
		{ -346, -4, "toon/lost_thimble", 200, 1 },
		{ -207, -2, "toon/lost_tape", 90, 1 },
		{ 207, -6, "toon/lost_button", 190, 1, 24, 0, 3 },
		{ 346, 3, "toon/lost_spool", 120, 1 },
		{ 485, 0, "toon/lost_pin", 100, 1 },
	},
}

function Seam.lost(seam: any): { any }
	local list = {}
	for _, row in LOST[if seam.along == "z" then 1 else 2] do
		table.insert(list, {
			recipe = row[3],
			x = seam.x + (if seam.along == "x" then row[1] else row[2]),
			z = seam.z + (if seam.along == "z" then row[1] else row[2]),
			turn = math.rad(row[4] + (if seam.along == "z" then 90 else 0)),
			scale = row[5],
			pitch = row[6] and math.rad(row[6]),
			up = row[8] or 0,
		})
	end
	return list
end

return Seam
