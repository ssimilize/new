--[[
	Deep: Burble's Hollow as numbers, in the frame of shared/Hollow (+z is the way out). Inside her is the sea, and it is dry: the ceiling is its
	surface from below. In the sand is a round window, and under it a hundred studs of deep water with a whale at the bottom. Pure.

		Deep.height(x, z) -> y           the sand, the window in it
		Deep.GLASS                       { x, z, r, y, deep }
		Deep.shelves                     { { x, z, r, y } }: a table of coral each, with a cup, and somebody asleep in it
		Deep.vents                       { { x, z, r } }: a bubble sits on each; it carries one up to the shelf of the same number
		Deep.decks                       what one can stand on: the shelves, then the bubbles (their y is moved by client/Burble)
		Deep.rim(share) -> x, z, turn    once round the window: the way of the one who polishes it
		Deep.Throws, Shy, Crumbs, DUCKS  what stands about: { recipe, x, z, turn, scale }
]]

type Any = any

local WALL = 57.4
local GLASS = { x = 0, z = -14, r = 13, y = 1.1, deep = 118 }

local Deep = { WALL = WALL, GLASS = GLASS, ROOF = 40, AWAY = -500, decks = {} :: { Any } }

local function at(angle: number, far: number): (number, number)
	return math.cos(math.rad(angle)) * far, math.sin(math.rad(angle)) * far
end

Deep.shelves, Deep.vents = {} :: { Any }, {} :: { Any }
for i, row in { { 165, 12 }, { 215, 17 }, { 325, 22 }, { 15, 27 } } do
	local x, z = at(row[1], 44)
	-- Its front looks into the middle.
	Deep.shelves[i] = { x = x, z = z, r = 8, y = row[2], turn = math.deg(math.atan2(-x, -z)), n = i }
	x, z = at(row[1], 30)
	Deep.vents[i] = { x = x, z = z, r = 4.6 }
end
for i, shelf in Deep.shelves do
	Deep.decks[i] = shelf
end
for i, vent in Deep.vents do
	Deep.decks[#Deep.shelves + i] = { x = vent.x, z = vent.z, r = vent.r, y = Deep.AWAY, bubble = i }
end

function Deep.height(x: number, z: number): number
	local far = math.sqrt((x - GLASS.x) ^ 2 + (z - GLASS.z) ^ 2)
	if far < GLASS.r then
		return GLASS.y
	end
	-- Ripples, as the water has drawn them; up a little towards the walls.
	local sand = 1.9
		+ 0.8 * math.sin(x * 0.09 + 2) * math.cos(z * 0.12)
		+ 0.3 * math.sin(z * 0.55 + 1.6 * math.sin(x * 0.12))
	sand += 2.4 * math.clamp((math.sqrt(x * x + z * z) - 40) / 17, 0, 1) ^ 2 * math.clamp((40 - z) / 20, 0, 1)
	return GLASS.y + (sand - GLASS.y) * math.clamp((far - GLASS.r) / 6, 0, 1)
end

function Deep.over(): boolean
	return false
end

function Deep.rim(share: number): (number, number, number)
	local a = share * 2 * math.pi
	local x, z = GLASS.x + math.cos(a) * (GLASS.r - 2), GLASS.z + math.sin(a) * (GLASS.r - 2)
	return x, z, math.atan2(GLASS.x - x, GLASS.z - z)
end

-- Jelly, asleep: it throws one up. In the form of Hollow.things.
Deep.Throws = {
	{ x = -21, z = 28, r = 8, high = 4.8, throw = 60, turn = 150 },
	{ x = 20, z = 28, r = 8, high = 4.8, throw = 60, turn = 200 },
	{ x = 0, z = -42, r = 8, high = 4.8, throw = 66, turn = 0 },
	{ x = -39, z = 30, r = 6, high = 3.8, throw = 54, turn = 130 },
	{ x = -13, z = 7, r = 6.5, high = 8, throw = 62, turn = -52, thing = "burble/pot" },
}
Deep.Shy = { { x = -15, z = -40 }, { x = 16, z = -41 } }
Deep.Crumbs = {
	{ "burble/castle", 37, 32, -130, 1 },
	{ "burble/kelp", -52, 0, 80, 1.1 },
	{ "burble/kelp", -46, -30, 40, 1 },
	{ "burble/kelp", 27, -46, -20, 1.2 },
	{ "burble/kelp", 54, -4, -90, 1 },
	{ "burble/kelp", -25, 47, 150, 0.8 },
	{ "burble/fan", -28, -43, 30, 1 },
	{ "burble/fan", 50, -12, -70, 1.1 },
	{ "burble/fan", 25, 48, 200, 0.8 },
	{ "burble/fan", -54, -10, 80, 0.9 },
	{ "burble/anemone", 13, 13, 0, 1 },
	{ "burble/anemone", -40, -6, 60, 1.2 },
	{ "burble/anemone", 22, -36, 0, 1.1 },
	{ "burble/star", -11, 20, 20, 1 },
	{ "burble/star", 34, 18, 90, 0.8 },
	{ "burble/star", -18, -34, 200, 1 },
	{ "burble/shell", 10, 35, 40, 1 },
	{ "burble/shell", -33, 20, -50, 1.3 },
	{ "burble/shell", 38, -6, 200, 1.1 },
}
-- From below: { how far from the middle, how fast, where it begins, scale }.
Deep.DUCKS = { { 21, 0.09, 0, 1 }, { 33, -0.06, 2.4, 0.75 }, { 11, 0.13, 4.2, 0.6 } }

function Deep.names(): { string }
	local seen, out = {}, {}
	for _, name in
		{
			"walls",
			"sand",
			"rim",
			"shaft",
			"glow",
			"ship",
			"whale",
			"whale_shut",
			"whale_open",
			"surface",
			"duck",
			"foot",
			"shelf",
			"vent",
			"bubble",
			"pup",
			"pup_awake",
			"seal",
			"seal_awake",
			"crab",
			"crab_glad",
			"sponge",
			"ray",
			"medusa",
			"pot",
			"fish1",
			"fish2",
			"fish3",
		}
	do
		table.insert(out, "burble/" .. name)
	end
	for _, row in Deep.Crumbs do
		if not seen[row[1]] then
			seen[row[1]] = true
			table.insert(out, row[1])
		end
	end
	return out
end

return Deep
