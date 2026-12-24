--[[
	Bloom: Posy's Hollow as numbers, in the frame of shared/Hollow (+z is the way out). Inside her it is always spring: a flower as large as a house
	has closed round a garden, and a vine climbs up through her ear. Pure.

		Bloom.height(x, z) -> y          the moss, the brook in it, the bridge over it
		Bloom.brook(x, z) -> studs       how far from the middle of the brook
		Bloom.EAR                        { x, z, r, low, high }: the way up; Bloom.wide(y) -> r
		Bloom.decks                      { { x, z, r, y } }: the leaves of the vine, each throws one to the next; the last is the daisy up there
		Bloom.down = true                she has jumped off: nothing catches her until she is at the bottom (only on her own phone)
		Bloom.Lost, Throws, Shy, HOME, Crumbs         what stands about: { recipe, x, z, turn, scale }
]]

type Any = any

local WALL = 57.4
local EAR = { x = 0, z = -20, r = 13, low = 40, high = 112 }
local UP, TOP = 8, 92 -- so many leaves, and so high is the daisy
local BROOK =
	{ { -56, -6 }, { -42, 4 }, { -22, 5 }, { -4, 12 }, { 14, 9 }, { 28, -2 }, { 44, -4 }, { 57, 4 } }
local BRIDGE = { x = 0, z = 11.5, half = 4, long = 7.5 }

local Bloom =
	{ WALL = WALL, EAR = EAR, BROOK = BROOK, BRIDGE = BRIDGE, UP = 74, down = false, decks = {} :: { Any } }

for k = 0, UP - 1 do
	local a = math.rad(90 + k * 75)
	Bloom.decks[k + 1] = {
		x = EAR.x + math.cos(a) * 7,
		z = EAR.z + math.sin(a) * 7,
		r = 5.4,
		y = 3 + (TOP - 3) * k / UP,
		turn = 90 - math.deg(a),
	}
end
Bloom.decks[UP + 1] = { x = EAR.x, z = EAR.z, r = 9, y = TOP, turn = 0, top = true }

function Bloom.brook(x: number, z: number): number
	local best = math.huge
	for i = 1, #BROOK - 1 do
		local a, b = BROOK[i], BROOK[i + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
		best = math.min(best, (a[1] + dx * t - x) ^ 2 + (a[2] + dz * t - z) ^ 2)
	end
	return math.sqrt(best)
end

function Bloom.height(x: number, z: number): number
	local y = 1.9 + 0.9 * math.sin(x * 0.13 + 1) * math.cos(z * 0.11) + 0.45 * math.sin(x * 0.27 + z * 0.19)
	-- Up a little towards the petals, level where one comes in.
	y += 1.6 * math.clamp((math.sqrt(x * x + z * z) - 40) / 17, 0, 1) ^ 2 * math.clamp((40 - z) / 20, 0, 1)
	y -= 2.6 * math.exp(-(Bloom.brook(x, z) / 3.1) ^ 2)
	local u, v = math.abs(x - BRIDGE.x), math.abs(z - BRIDGE.z)
	if u < BRIDGE.half and v < BRIDGE.long then
		y = math.max(y, 1.7 + 1.7 * (1 - (v / BRIDGE.long) ^ 2))
	end
	return math.max(0, y)
end

function Bloom.wide(y: number): number
	return EAR.r - 3 * math.clamp((y - EAR.low) / (EAR.high - EAR.low), 0, 1)
end

function Bloom.over(): boolean
	return false
end

-- { recipe, x, z, turn, scale }: they sleep, until the bee has been there, or a kitten. "_open" is the same one awake.
Bloom.Lost = {
	{ "bloom/tulip", -19, 37, 10, 1 },
	{ "bloom/daisy", 19, 38, -20, 1 },
	{ "bloom/poppy", -44, 18, 40, 1.05 },
	{ "bloom/tulip", 44, 14, -50, 1.15 },
	{ "bloom/daisy", -31, -13, 60, 1.1 },
	{ "bloom/poppy", 27, -18, -40, 0.95 },
	{ "bloom/tulip", -15, -45, 20, 1.2 },
	{ "bloom/daisy", 15, -46, -15, 1.2 },
}
-- Toadstools: they throw one up. In the form of Hollow.things.
Bloom.Throws = {
	{ x = -31, z = 24, r = 7.5, high = 6.4, throw = 58, turn = 30 },
	{ x = 33, z = 26, r = 7.5, high = 6.4, throw = 58, turn = -60 },
	{ x = -45, z = -13, r = 7, high = 6.2, throw = 66, turn = 100 },
	{ x = 12, z = 24, r = 6, high = 6, throw = 62, turn = 0 },
}
Bloom.Shy = { { x = -30, z = -34 }, { x = 28, z = -36 } }
-- An acorn with a door: here lives the bee.
Bloom.HOME = { x = 45, z = -17, turn = -65, scale = 1.4 }
Bloom.Crumbs = {
	{ "bloom/pea", -10, 26, 0, 1 },
	{ "bloom/pea", -8, 29, 80, 0.8 },
	{ "bloom/pea", 26, 14, 40, 0.9 },
	{ "bloom/snail", -35, 38, 140, 1 },
	{ "bloom/snail", 18, -31, 200, 0.8 },
	{ "bloom/can", 34, -8, -30, 1 },
	{ "bloom/pod", -13, -8, 60, 1 },
	{ "bloom/pod", 38, 34, -20, 0.8 },
	{ "bloom/ferns", -51, 6, 90, 1 },
	{ "bloom/ferns", 50, -3, -90, 1 },
	{ "bloom/ferns", -34, -41, 40, 1.2 },
	{ "bloom/ferns", 37, -38, -40, 1.1 },
	{ "bloom/ferns", 0, -52, 0, 1.2 },
	{ "bloom/ferns", 47, 26, -110, 0.9 },
	{ "bloom/ferns", -48, 28, 110, 1 },
}

-- Small things on the moss, { recipe, x, z, turn, scale }: petals on the path, the rest beside it and nowhere in a brook, a hat or a flower.
Bloom.Small = {} :: { Any }
do
	local function clear(x: number, z: number): boolean
		if x * x + z * z > 51 * 51 or Bloom.brook(x, z) < 4.4 or (x - EAR.x) ^ 2 + (z - EAR.z) ^ 2 < 25 then
			return false
		end
		for _, p in Bloom.Throws do
			if (x - p.x) ^ 2 + (z - p.z) ^ 2 < (p.r + 1) ^ 2 then
				return false
			end
		end
		for _, p in Bloom.Lost :: { Any } do
			if (x - p[2]) ^ 2 + (z - p[3]) ^ 2 < 25 then
				return false
			end
		end
		return (x - Bloom.HOME.x) ^ 2 + (z - Bloom.HOME.z) ^ 2 > 64
	end
	for i = 1, 150 do
		local a, far = i * 2.39996, 51 * math.sqrt(i / 150)
		local x, z = math.cos(a) * far, math.sin(a) * far
		local path = math.abs(x - 2.2 * math.sin(z * 0.16))
		if clear(x, z) then
			local name = if z > -6 and path < 3.5
				then "fallen"
				elseif path < 6 and z > -6 then "pebbles"
				elseif i % 3 == 0 then "clover"
				else "tuft"
			table.insert(Bloom.Small, { "bloom/" .. name, x, z, i * 77 % 360, 0.8 + i % 5 * 0.13 })
		end
	end
end

function Bloom.names(): { string }
	local seen, out = {}, {}
	for _, name in
		{
			"petals1",
			"petals2",
			"veins",
			"ear",
			"moon",
			"moss",
			"brook",
			"bridge",
			"vine",
			"leaf",
			"crown",
			"bell",
			"acorn",
			"bee",
			"bee_glad",
			"wing",
			"sprout1",
			"sprout2",
			"sprout3",
			"seed",
			"tulip_open",
			"daisy_open",
			"poppy_open",
			"ray",
		}
	do
		table.insert(out, "bloom/" .. name)
	end
	for _, list in { Bloom.Lost, Bloom.Crumbs, Bloom.Small } do
		for _, row in list :: { Any } do
			if not seen[row[1]] then
				seen[row[1]] = true
				table.insert(out, row[1])
			end
		end
	end
	return out
end

return Bloom
