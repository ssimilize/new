--[[
	Palette: what the ground of each land is made of. Terrain has slots; 23 to 63 are free for looks of our own.

	  Palette.Slots[slot] = { material, variant, colour }     what the server lays into the terrain
	  Palette.Of[land] = { top, patch, cliff, road, shore, bloom = { slots }, weave, rare, clover }   painted also { summer, autumn, winter }
	                                                          bloom: what else lies in the meadow; weave: how (Ground.Look): spots of
	                                                          flowers, the squares of a quilt, strokes of a brush; rare: so much
	                                                          less of it; clover: a third green that lies between the two
	  Palette.Flower[slot] = "pink" | "sun" | "lilac"         what blooms on this ground of Toon
	  Palette.Tuft[land][slot] = kind                         the tuft in the colour of this ground
	  Palette.BED, Palette.SEAM, Palette.HEM                  the ground under water, the cloth of the seams and its hem
	  Palette.Variants[name] = { base, StudsPerTile, maps }   Roblox's own maps, nothing uploaded. Without a colour map the
	                                                          ground has exactly the colour of its slot

	The light of the day lifts greens (seen in Studio at noon: 72C94A becomes 73E43A), so they are laid in softer than they shall look.

	A cliff is a darker brother of the meadow it belongs to: from far away the engine draws slopes coarsely, and brown spots in
	a green meadow looked like dirt.
]]

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local Palette = {}

local FLAT = 9873282563
Palette.Variants = {
	LandFlat = { base = "Grass", StudsPerTile = 6, RoughnessMap = FLAT },
	LandRock = { base = "Rock", StudsPerTile = 6, RoughnessMap = FLAT },
	LandWay = { base = "Ground", StudsPerTile = 6, RoughnessMap = FLAT },
	LandSand = { base = "Sand", StudsPerTile = 6, RoughnessMap = FLAT },
	LandFelt = { base = "Snow", StudsPerTile = 18, NormalMap = 14108663154, RoughnessMap = 14108663726 },
	LandClay = { base = "Sandstone", StudsPerTile = 40, NormalMap = 14108671870, RoughnessMap = 14108672378 },
}

local G, R, W, S =
	{ "Grass", "LandFlat" }, { "Rock", "LandRock" }, { "Ground", "LandWay" }, { "Sand", "LandSand" }
local F, C = { "Snow", "LandFelt" }, { "Sandstone", "LandClay" }

-- top, patch, cliff, road
local ROWS: { { any } } = {
	{ "toon", G, 0x7DB557, G, 0x46A04E, R, 0x3A8A4B, W, 0xF7D79E },
	{ "jelly", G, 0x35DDC2, G, 0x8BF08A, R, 0xFF5FA6, W, 0xFFC4E0 },
	{ "clay", C, 0xE07A4B, C, 0xCF6240, C, 0xB54A32, C, 0xF6C47C },
	{ "plush", F, 0xF7A1BF, F, 0xB6A0EA, F, 0xE8789E, F, 0xFFE5B8 },
	{ "foil", R, 0x3B2A8C, R, 0x55309C, R, 0x24185E, W, 0xFFD35A },
	{ "painted", G, 0x9CD66B, G, 0xFF9CC4, R, 0x3E8F63, W, 0xE9AE4C },
	{ "film", W, 0xDAD4C6, W, 0xB9B3A6, R, 0x55534F, R, 0x232326 },
	{ "fluff", F, 0xFFFFFF, F, 0xE4DAFF, F, 0xC7B8F4, F, 0xFFD9BE },
	{ "moon", C, 0xCBC3E2, C, 0xA99FCB, C, 0x74699E, C, 0xF6E7B4 },
}

local slots: { [number]: any } = {}
local of: { [string]: { [string]: number } } = {}
local nextSlot = 23
local function slot(look: any, hex: number): number
	slots[nextSlot] = { look[1], look[2], rgb(hex) }
	nextSlot += 1
	return nextSlot - 1
end
for _, row in ROWS do
	of[row[1]] = {
		top = slot(row[2], row[3]),
		patch = slot(row[4], row[5]),
		cliff = slot(row[6], row[7]),
		road = slot(row[8], row[9]),
	}
	of[row[1]].shore = of[row[1]].road
	of[row[1]].low = -1e9 -- a slope below this height is no cliff
end
of.painted.summer = slot(G, 0xF2D24B)
of.painted.autumn = slot(G, 0xF08A3C)
of.film.lining = of.clay.cliff -- the red of a cinema curtain; the asphalt of its roads stood on the horizon like a black hole at dusk
of.painted.winter = of.fluff.top -- there are 41 slots and no more: what is nearly the same colour is the same

local LILAC = slot(G, 0xB690FF)
of.toon.bloom, of.toon.weave, of.toon.rare = { of.painted.patch, of.painted.summer, LILAC }, "spots", 0.14
of.toon.clover, of.toon.low = of.painted.top, 13
of.jelly.bloom, of.jelly.weave, of.jelly.rare = { of.painted.patch, LILAC }, "spots", 0.16
of.plush.bloom, of.plush.weave = { of.plush.patch, of.plush.road, slot(F, 0x8FD6F2) }, "quilt"
of.painted.bloom, of.painted.weave = { of.toon.top, of.painted.summer }, "strokes"
of.fluff.bloom, of.fluff.weave, of.fluff.rare = { of.plush.top, of.plush.patch }, "spots", 0.14
of.moon.bloom, of.moon.weave, of.moon.rare = { of.moon.road }, "spots", 0.1
-- What grows on a field of colour has the colour of the field: slot -> kind of tuft (Kit/grass). Every other one is "tuft".
Palette.Tuft = {
	plush = { [of.plush.patch] = "tuft_lilac", [of.plush.bloom[3]] = "tuft_blue" },
	jelly = { [of.painted.patch] = "tuft_pink", [LILAC] = "tuft_lilac" },
}
Palette.Flower = { [of.painted.patch] = "pink", [of.painted.summer] = "sun", [LILAC] = "lilac" }

-- The fields of blossoms (content/Skies): the ground and the swirl in it, so that one sees from a hill where candy floss grows.
Palette.Field = {
	toon = { of.painted.patch, of.jelly.road },
	plush = { of.fluff.top, of.plush.cliff },
	jelly = { of.jelly.road, of.jelly.cliff },
}

-- What is printed on the squares of the quilt: a paler thread of the cloth it lies on. Only the drawn ground has it (shared/Drawn), the
-- terrain has no slot left for it. slot of the cloth -> slot of the print
Palette.Drawn = {
	[101] = { "Snow", "LandFelt", rgb(0xFFCADB) },
	[102] = { "Snow", "LandFelt", rgb(0xD3C4F8) },
	[103] = { "Snow", "LandFelt", rgb(0xFFD0A6) },
	[104] = { "Snow", "LandFelt", rgb(0xC4EDFB) },
}
Palette.Print = {
	[of.plush.top] = 101,
	[of.plush.patch] = 102,
	[of.plush.road] = 103,
	[of.plush.bloom[3]] = 104,
}

-- What the drawn ground of a land is made of, and how much stronger its paint is for it: a matt material swallows light. Seen in Studio on
-- 25 December 2026, five materials at one spot (previews/film/studio_night_1/matt_*.jpg, labs/openland/matt.luau): SmoothPlastic lies on a
-- lawn like glass and mirrors a low sun and every lamp; Rubber is as flat and has none of it; Plaster is felt. Jelly may shine.
Palette.Skin = {
	toon = { "Rubber", 1.18 },
	plush = { "Plaster", 1.1 },
	jelly = { "SmoothPlastic", 1 },
}
Palette.MATT = Palette.Skin.toon -- the lands that have none of their own yet

Palette.Slots = slots
Palette.Of = of
Palette.BED = slot(S, 0x2C9FC4)
Palette.SEAM = of.plush.road

return Palette
