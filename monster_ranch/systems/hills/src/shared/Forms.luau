--[[
	Forms: how each Hill lies there (Form.luau says what the words mean), and where its loose parts are, in its own frame (front +z).

	  head, ears, paws    CFrames as { x, y, z, turn about x, y, z in degrees }
	  groves              what grows on it: { recipe, x, z, turn, scale }
	  rings              rows of one thing round it: { recipe, height, from, to (degrees, 90 = front), how many, scale }
	  load                and is still there when it stands: { recipe, x, y, z from the anchor, scale, anchor of the puppet ("back"), turn,
	                      leaning forward, leaning aside }; -z is where the pet looks
	  arms                { points = { { x, middle, z, radius } }, ridge }: only for feet and for the recipe, the body mesh has none
	  parts               what lies over it and is no place to stand: { recipe, x, y, z, turn about x, y, z }
	  lights              { y, z } of the eight lights of an itch that wants eight Big (34, 128)
	  glow                true: it has a recipe _glow and _glow_awake for what lights up when it opens an eye
]]

-- An arm of Blot: out of the hill at `angle` (degrees, 90 = front), a tip that swings aside. Each point { x, middle, z, radius }.
local function arm(angle: number, swing: number, last: { { number } }?): any
	local points = {}
	local function at(far: number, turn: number, y: number, r: number)
		local a = math.rad(angle + turn)
		table.insert(points, { math.cos(a) * far, y, math.sin(a) * far, r })
	end
	at(34, 0, 20, 20)
	at(62, 0, 10, 18)
	at(88, swing * 0.12, 6, 14)
	for _, p in last or { { 108, swing * 0.4, 4, 11 }, { 120, swing, 5, 7.5 }, { 114, swing * 1.6, 9, 4 } } do
		at(p[1], if last then p[2] else p[2], p[3], p[4])
	end
	local top = {}
	for i, p in points do
		top[i] = { p[1], p[2] + p[4], p[3] }
	end
	return { points = points, ridge = { wide = 15, points = top } }
end

return {
	-- A cat like a loaf: hips high, head on the paws, the tail around it as a ramp up to the back.
	bolster = {
		domes = {
			{ 0, 24, 62, 58, 72 }, -- shoulders
			{ 0, -16, 72, 62, 92 },
			{ 0, -54, 80, 58, 104 }, -- hips
			{ -62, -42, 42, 52, 58 }, -- thighs
			{ 62, -42, 42, 52, 58 },
			{ 0, 56, 44, 34, 42 }, -- the neck goes under the head
			{ 70, 62, 21, 22, 19 }, -- the tip of his tail
		},
		-- Only for feet: the head and the paws are pieces of their own.
		feet = {
			{ 0, 76, 57, 48, 60 },
			{ -44, 100, 20, 27, 25 },
			{ 44, 100, 20, 27, 25 },
		},
		ridges = {
			{
				wide = 18,
				points = {
					{ 70, 12, 62 },
					{ 94, 20, 30 },
					{ 105, 32, -10 },
					{ 99, 45, -52 },
					{ 72, 61, -88 },
					{ 32, 80, -98 },
					{ 0, 99, -66 },
				},
			},
		},
		reach = 150,
		middle = { 4, -16 },
		head = { 0, 0, 74, 0, 0, 0 },
		ears = { { -33, 50, 66, -10, 20, 24 }, { 33, 50, 66, -10, -20, -24 } },
		paws = { { -45, 0, 104, 0, -8, 0 }, { 45, 0, 104, 0, 8, 0 } },
		load = {
			{ "toon/sod_cap", 0, 0, 0, 1, "head" },
			{ "toon/sod_collar", 0, 0, 0, 1, "neck" },
			{ "toon/sod_rug", 0, 0, 0, 1 },
			{ "toon/cottage", -9, 6, 12, 0.5, "head", 200 },
			{ "toon/sunflower", 13, 6, 14, 0.8, "head", 160 },
			{ "toon/lolly", 16, 4, 4, 0.75, "head", 0, 0, -16 },
			{ "toon/lolly", -17, 4, 6, 0.65, "head", 0, 0, 14 },
			-- All of it leans outwards and holds on.
			{ "toon/mill", -34, 2, -8, 0.4, "back", 180, 0, 17 },
			{ "toon/mill_sails", -34, 2, -8, 0.4, "back", 180, 0, 17 },
			{ "toon/lolly", 36, 0, -6, 1.5, "back", 0, 0, -20 },
			{ "toon/lolly", 44, -4, 14, 1.2, "back", 0, 0, -28 },
			{ "toon/sunflower", 24, 2, 4, 1.4, "back", 200, 0, -12 },
			{ "toon/lolly", -46, -6, 22, 1.3, "back", 0, 0, 27 },
			{ "toon/cottage", -20, 1, 24, 0.7, "back", 200, 0, 9 },
		},
		glow = true,
		mill = { -26, -58, 24, 0.42, -20 }, -- x, z, turn, scale, sunk (its origin is the hub)
		groves = {
			{ "toon/bolster_cloud", -60, 40, -24, 1.05, 7 },
			{ "toon/bolster_cloud", 60, 36, 24, 1.05, 7 },
			{ "toon/bolster_tail", 2, -88, 0, 0.95, 12 },
			{ "toon/cottage", 20, -34, 40, 0.95, 5 },
			{ "toon/cottage", -46, -20, -30, 0.8, 7 },
			{ "toon/cottage", 50, -62, 20, 0.7, 6 },
			{ "toon/grove", -14, -78, 20, 0.6, 2 },
			{ "toon/lolly", -34, -8, 60, 1.6 },
			{ "toon/lolly", -58, -40, 10, 1.5 },
			{ "toon/lolly", -66, -58, 110, 1.9 },
			{ "toon/lolly", 40, -26, 200, 1.7 },
			{ "toon/lolly", 34, -48, 250, 1.4 },
			{ "toon/lolly", -24, 14, 80, 1.3 },
			{ "toon/lolly", 28, 10, 300, 1.5 },
			{ "toon/lolly", 40, 26, 340, 1.1 },
			{ "toon/lolly", 6, -88, 30, 1.6 },
			{ "toon/lolly", 58, -34, 90, 1.2 },
			{ "toon/lolly", -8, 0, 170, 1.8 },
			{ "toon/lolly", -76, -26, 210, 1.2 },
			{ "toon/sunflower", 8, 18, 0, 1.4 },
			{ "toon/sunflower", -14, 26, 40, 1.2 },
		},
	},
	-- A hare on her back: belly up, the chin on it, two soles towards you, ears like poplars.
	posy = {
		domes = {
			{ 0, 12, 64, 54, 80 }, -- belly
			{ 0, -30, 76, 60, 86 },
			{ 0, -66, 56, 44, 62 }, -- shoulders
			{ -50, 34, 36, 44, 46 }, -- thighs
			{ 50, 34, 36, 44, 46 },
			{ 66, -34, 30, 30, 34 }, -- the tail, a bed of its own
		},
		feet = {
			{ 0, 20, 44, 42, 112 },
			{ -44, 82, 25, 19, 64 },
			{ 40, 86, 25, 19, 64 },
		},
		reach = 130,
		middle = { 0, -14 },
		head = { 0, 46, 12, -6, 0, 0 },
		ears = { { -15, 104, 8, -4, 10, 13 }, { 15, 104, 8, -7, -10, -17 } },
		paws = { { -44, 0, 82, -12, -8, 7 }, { 40, 0, 86, -12, 8, -7 } },
		load = {
			{ "toon/sod_cap", 0, 0, 0, 1, "head" },
			{ "toon/sod_collar", 0, 0, 0, 1, "neck" },
			{ "toon/sod_rug", 0, 0, 0, 1 },
			{ "toon/sunflower", -30, 0, -4, 1.5, "back", 200, 0, 18 },
			{ "toon/sunflower", 32, 0, -2, 1.4, "back", 160, 0, -20 },
			{ "toon/cottage", 0, 4, 20, 0.8, "back", 180, 0, 6 },
			{ "toon/sunflower", -24, 1, 26, 1.4, "back", 200, 0, 14 },
			{ "toon/lolly", 26, 1, 24, 1.4, "back", 0, 0, -16 },
		},
		rings = {
			{ "toon/posy_bed", 24, 196, 344, 7, 1.15 },
			{ "toon/posy_bed", 24, 148, 176, 2, 1.15 },
			{ "toon/posy_bed", 24, 4, 32, 2, 1.15 },
			{ "toon/posy_bed", 44, 176, 364, 7, 1 },
			{ "toon/posy_bed", 60, 200, 340, 4, 0.9 },
		},
		groves = {
			{ "toon/posy_clock", 66, -34, 0, 1.1, -14 },
			{ "toon/flowers", -30, -38, 0, 1.3, 1 },
			{ "toon/flowers", 0, -50, 40, 1.3, 1 },
			{ "toon/flowers", 30, -40, 80, 1.3, 1 },
			{ "toon/flowers", -48, -16, 20, 1.3, 1 },
			{ "toon/flowers", 50, -12, 120, 1.3, 1 },
			{ "toon/flowers", -20, -74, 200, 1.3, 1 },
			{ "toon/flowers", 24, -78, 260, 1.3, 1 },
			{ "toon/sunflower", -40, -52, 0, 1.4 },
			{ "toon/sunflower", -14, -62, 20, 1.6 },
			{ "toon/sunflower", 14, -64, -20, 1.5 },
			{ "toon/sunflower", 42, -56, 10, 1.4 },
			{ "toon/sunflower", -58, -34, 30, 1.2 },
			{ "toon/cottage", -4, -30, 180, 0.7, 6 },
			{ "toon/lolly", 56, -62, 0, 1.3 },
			{ "toon/lolly", -62, -58, 90, 1.4 },
		},
	},
	-- All hat: it stands in the meadow like a dark hill, and round it lie eight arms.
	blot = {
		domes = {
			{ 0, -4, 66, 62, 40 },
			{ -30, -34, 34, 30, 34 },
			{ 32, -30, 36, 32, 32 },
		},
		feet = {
			{ 0, 6, 50, 46, 118 },
		},
		arms = {
			arm(70, -26),
			-- The tip of this one bends over the way down to him.
			arm(104, 0, {
				{ 112, -5, 6, 11 },
				{ 123, -5, 18, 7 },
				{ 127, 2, 27, 5.4 },
				{ 128, 10, 23, 4.4 },
				{ 128, 15, 11, 3 },
			}),
			arm(150, 26),
			arm(196, -24),
			arm(238, 24),
			arm(-68, -24),
			arm(-22, 26),
			arm(28, 24),
		},
		reach = 78,
		middle = { 0, -4 },
		head = { 0, 20, 6, -3, 0, 0 },
		ears = { { 0, 136, -4, 0, -20, 0 } },
		paws = { { -30, 26, 52, 0, 26, -18 }, { 30, 26, 52, 0, -26, 18 } },
		load = {
			{ "toon/sod_collar", 0, 0, 0, 1, "neck" },
			{ "toon/lolly", -26, 0, 4, 1.3, "back", 0, 0, 20 },
			{ "toon/lolly", 28, 0, 8, 1.1, "back", 0, 0, -22 },
			{ "toon/sunflower", 6, 0, 14, 1.3, "back", 180, 14, 0 },
		},
		glow = true,
		groves = {
			{ "toon/blot_drawing", 88, 92, 24, 3.4, 0 }, -- he draws somebody else where he is
			{ "toon/lolly", -44, -34, 20, 1.7 },
			{ "toon/lolly", 46, -30, 110, 1.9 },
			{ "toon/lolly", 24, -52, 200, 1.5 },
			{ "toon/lolly", -22, -56, 300, 1.8 },
			{ "toon/grove", -2, -52, 40, 0.5, 2 },
			{ "toon/sunflower", 56, -4, 0, 1.3 },
			{ "toon/sunflower", -56, -6, 40, 1.4 },
			{ "toon/flowers", -52, 14, 0, 1.2, 1 },
			{ "toon/flowers", 52, 18, 60, 1.2, 1 },
		},
	},
	-- A cloud that lies on its belly, the head before it, the rainbow from her crown to her tail.
	mizzle = {
		domes = {
			{ 0, -18, 72, 74, 76 },
			{ -40, 8, 40, 40, 54 },
			{ 40, 8, 40, 40, 54 },
			{ 0, -62, 48, 40, 60 },
		},
		feet = { { 0, 60, 48, 44, 78 } },
		reach = 112,
		middle = { 0, -14 },
		head = { 0, 8, 60, 0, 0, 0 },
		ears = { { -25, 62, 56, 0, 0, 8 }, { 25, 62, 56, 0, 180, -8 } },
		paws = { { -25, 0, 98, 0, -14, 0 }, { 25, 0, 98, 0, 14, 0 } },
		parts = { { "plush/mizzle_rainbow", 0, 0, 0, 0, 0, 0 } },
		load = {
			{ "plush/quilt_rug", 0, -6, 0, 0.9 },
			{ "plush/sheep", -26, 6, 4, 0.9, "back", 40, 0, 14 },
			{ "plush/sheep", 24, 6, 18, 0.8, "back", -70, 0, -16 },
			{ "plush/tree", -34, 0, 24, 1.1, "back", 0, 0, 24 },
			{ "plush/tree", 38, 0, 2, 1.2, "back", 0, 0, -22 },
			{ "plush/flowers", 4, 4, 30, 1.6, "back", 0, 12, 0 },
		},
		groves = {
			{ "plush/sheep", -34, -8, 60, 1, 4 },
			{ "plush/sheep", 32, -22, -40, 0.9, 4 },
			{ "plush/sheep", -16, -64, 130, 0.8, 4 },
			{ "plush/tree", -56, -26, 0, 1.1, 5 },
			{ "plush/tree", 54, -36, 60, 1.2, 5 },
			{ "plush/tree", 26, -72, 120, 1, 5 },
			{ "plush/flowers", -28, 14, 0, 1.3, 2 },
			{ "plush/flowers", 34, 10, 80, 1.3, 2 },
			{ "plush/flowers", 48, -8, 160, 1.2, 2 },
			{ "plush/flowers", -44, -46, 220, 1.3, 2 },
		},
	},
	-- A hare like a loaf under a coat of leaves, the ears laid out to both sides like two roads.
	dowager = {
		domes = {
			{ 0, 14, 56, 50, 68 }, -- shoulders
			{ 0, -24, 68, 58, 90 },
			{ 0, -58, 66, 46, 92 }, -- hips
			{ -48, -46, 38, 44, 56 },
			{ 48, -46, 38, 44, 56 },
			{ 0, 48, 42, 32, 42 },
			{ 0, -106, 20, 20, 26 }, -- the tail
		},
		feet = {
			{ 0, 70, 50, 46, 72 },
			{ -34, 100, 17, 26, 20 },
			{ 34, 100, 17, 26, 20 },
			{ -76, 74, 34, 28, 20 },
			{ 76, 74, 34, 28, 20 },
		},
		reach = 132,
		middle = { 0, -16 },
		head = { 0, 0, 68, 0, 0, 0 },
		ears = { { -18, 60, 64, 0, -66, 0 }, { 18, 60, 64, 0, 66, 0 } },
		paws = { { -34, 0, 100, 0, -8, 0 }, { 34, 0, 100, 0, 8, 0 } },
		load = {
			{ "plush/quilt_rug", 0, -4, 0, 0.95 },
			{ "plush/tree", -36, 0, 0, 1.2, "back", 0, 0, 22 },
			{ "plush/tree", 34, 0, 16, 1.1, "back", 0, 0, -24 },
			{ "plush/sheep", 6, 6, 22, 0.9, "back", 160, 0, 8 },
			{ "plush/flowers", 16, 4, 2, 1.5, "back", 0, 0, -10 },
			{ "plush/flowers", -14, 4, 34, 1.4, "back", 60, 10, 6 },
		},
		rings = {
			{ "plush/dowager_leaf", 22, 158, 382, 11, 1.1 },
			{ "plush/dowager_leaf", 42, 144, 396, 11, 1.05 },
			{ "plush/dowager_leaf", 60, 150, 390, 9, 1 },
			{ "plush/dowager_leaf", 76, 172, 368, 6, 1 },
		},
		groves = {
			{ "plush/dowager_moon", 0, -52, 0, 1.1, 1 },
			{ "plush/tree", -34, -10, 0, 0.9, 3 },
			{ "plush/tree", 36, -84, 90, 1, 4 },
			{ "plush/flowers", 26, -14, 30, 1.2, 2 },
			{ "plush/flowers", -40, -78, 90, 1.2, 2 },
			{ "plush/sheep", 14, 6, 70, 0.7, 2 },
		},
	},
	-- He sleeps on his feet: a mountain in a robe, the head sunk upon the scarf.
	floe = {
		domes = {
			{ 0, -6, 62, 54, 112 },
			{ 0, -14, 80, 68, 46 },
			{ 0, -30, 84, 62, 26 },
		},
		feet = {
			{ 0, 6, 50, 48, 154 },
			{ 0, 34, 38, 32, 80 },
			{ -26, 74, 22, 24, 13 },
			{ 26, 74, 22, 24, 13 },
		},
		reach = 100,
		middle = { 0, -12 },
		head = { 0, 98, 10, 9, 0, 0 },
		ears = { { 0, 159, 0, 0, 0, 0 } },
		paws = { { -26, 0, 70, 0, -12, 0 }, { 26, 0, 70, 0, 12, 0 } },
		lights = { 96, -62 },
		load = {
			{ "plush/quilt_rug", 0, -4, 0, 0.8 },
			{ "plush/tree", -28, 0, 6, 1.1, "back", 0, 0, 20 },
			{ "plush/tree", 30, 0, 12, 1.2, "back", 0, 0, -22 },
			{ "plush/sheep", 0, 6, 16, 0.9, "back", 200, 0, 6 },
			{ "plush/flowers", -8, 4, 32, 1.4, "back", 0, 12, 0 },
		},
		groves = {
			{ "plush/floe_egg", 0, 94, 0, 1.1, 0 },
			{ "plush/tree", -56, -44, 0, 1.1, 5 },
			{ "plush/tree", 58, -36, 90, 1.2, 5 },
			{ "plush/tree", 6, -78, 30, 1, 4 },
			{ "plush/sheep", -66, -14, 100, 0.8, 4 },
			{ "plush/sheep", 32, -66, -20, 0.8, 4 },
			{ "plush/flowers", 66, -10, 0, 1.3, 2 },
			{ "plush/flowers", -36, -70, 70, 1.3, 2 },
		},
	},
	-- Flat on her belly with all fours out, a wave of water from her back over her brow, a little sea on top.
	burble = {
		domes = {
			{ 0, 12, 60, 56, 62 }, -- shoulders
			{ 0, -36, 70, 62, 68 },
			{ 0, -78, 52, 44, 50 }, -- hips
			{ -54, 34, 30, 34, 32 },
			{ 54, 34, 30, 34, 32 },
			{ -54, -70, 32, 36, 34 },
			{ 54, -70, 32, 36, 34 },
			{ 0, 50, 44, 34, 40 },
		},
		feet = {
			{ 0, 70, 50, 42, 68 },
			{ -26, 106, 16, 22, 18 },
			{ 26, 106, 16, 22, 18 },
			{ 86, -22, 20, 20, 24 },
		},
		reach = 124,
		middle = { 0, -18 },
		head = { 0, 4, 68, 0, 0, 0 },
		ears = { { 40, 44, 58, 0, 14, 0 }, { -40, 44, 58, 0, 166, 0 } },
		paws = { { -28, 0, 104, 0, -10, 0 }, { 28, 0, 104, 0, 10, 0 } },
		parts = {
			{ "jelly/burble_wave", 0, 0, 0, 0, 0, 0 },
			{ "jelly/burble_fan", 0, 24, -108, 0, 0, 0 },
			{ "jelly/burble_chest", 86, 4, -22, 0, 70, -7 },
		},
		load = {
			{ "jelly/shore_rug", 0, -6, 6, 0.86 },
			{ "jelly/lolly", -32, 0, 10, 1.1, "back", 0, 0, 24 },
			{ "jelly/lolly", 34, 0, 22, 1, "back", 90, 0, -20 },
			{ "jelly/cane", 22, 0, 36, 1, "back", 40, 14, -10 },
			{ "jelly/burble_chest", -24, 4, 32, 0.7, "back", 200, 0, 14 },
		},
		groves = {
			{ "jelly/burble_sea", 0, -38, 20, 1, 5 },
			{ "jelly/lolly", -46, -8, 30, 1.1, 5 },
			{ "jelly/lolly", 44, -14, 200, 1.2, 5 },
			{ "jelly/lolly", 28, -86, 120, 1, 5 },
			{ "jelly/cane", -30, -84, 60, 1.1, 5 },
			{ "jelly/cane", 46, -54, 160, 1, 5 },
			{ "jelly/cherry", -50, -42, 0, 1, 4 },
		},
	},
	-- Flat on the water, the wings out to both sides, the ends rolled up.
	pancake = {
		domes = {
			{ 0, -4, 66, 58, 32 },
			{ 0, 24, 46, 34, 28 },
			{ -58, -6, 52, 40, 23 },
			{ 58, -6, 52, 40, 23 },
			{ -94, -14, 34, 28, 15 },
			{ 94, -14, 34, 28, 15 },
		},
		feet = {
			{ 0, -14, 40, 40, 66 }, -- the glass
			{ 0, 44, 42, 32, 46 },
			{ 46, -84, 26, 18, 17 },
			{ -114, -12, 16, 18, 34 },
			{ 114, -12, 16, 18, 34 },
		},
		reach = 132,
		middle = { 0, -4 },
		head = { 0, 2, 44, 0, 0, 0 },
		ears = { { -24, 40, 40, 0, -10, 18 }, { 24, 40, 40, 0, 10, -18 } },
		paws = { { -104, 2, -12, 0, 180, 0 }, { 104, 2, -12, 0, 0, 0 } },
		parts = {
			{ "jelly/pancake_dome", 0, 27, -14, 0, 0, 0 },
			{ "jelly/pancake_tail", 0, 6, -52, 0, 0, 0 },
		},
		lights = { 30, 112 },
		load = {
			{ "jelly/shore_rug", 0, -10, 26, 0.7 },
			{ "jelly/lolly", -34, -4, 24, 1.1, "back", 0, 0, 26 },
			{ "jelly/lolly", 36, -4, 34, 1, "back", 80, 0, -24 },
			{ "jelly/cane", 12, -4, 50, 1.1, "back", 0, 18, 6 },
			{ "jelly/cherry", -14, -2, 48, 1, "back", 0, 12, 10 },
		},
		groves = {
			{ "jelly/lolly", -50, -6, 0, 1.1, 3 },
			{ "jelly/lolly", 54, -14, 120, 1.2, 3 },
			{ "jelly/lolly", -74, -18, 60, 0.9, 3 },
			{ "jelly/cane", 74, -4, 20, 1, 3 },
			{ "jelly/cane", -42, -32, 220, 1.1, 3 },
			{ "jelly/cherry", 42, -36, 0, 1, 2 },
			{ "jelly/cherry", -60, 10, 90, 0.8, 2 },
		},
	},
	-- Furled and upright on the cape, the face in the lowest fold, the handle out into the surf.
	lamplight = {
		domes = {
			{ 0, -8, 24, 24, 146 },
			{ 0, -8, 37, 37, 112 },
			{ 0, -8, 50, 50, 70 },
			{ 0, -8, 62, 60, 30 },
		},
		feet = { { 0, 34, 44, 36, 58 }, { -30, 74, 24, 20, 9 }, { 30, 74, 24, 20, 9 } },
		arms = {
			{
				ridge = {
					wide = 12,
					points = {
						{ -28, 18, -34 },
						{ -46, 17, -55 },
						{ -61, 17, -76 },
						{ -69, 16, -101 },
						{ -59, 11, -123 },
						{ -36, 4, -127 },
						{ -20, 2, -114 },
					},
				},
			},
		},
		reach = 80,
		middle = { 0, -8 },
		glow = true,
		head = { 0, 4, 34, 0, 0, 0 },
		ears = { { 24, 54, 34, 0, 0, 0 }, { -24, 54, 34, 0, 180, 0 } },
		paws = { { -30, 0, 78, 0, -14, 0 }, { 30, 0, 78, 0, 14, 0 } },
		parts = { { "jelly/lamplight_handle", 0, 0, 0, 0, 0, 0 } },
		lights = { 90, -52 },
		load = {
			{ "jelly/shore_rug", 0, -8, 10, 0.6 },
			{ "jelly/cane", -22, 0, 10, 1.1, "back", 0, 0, 24 },
			{ "jelly/lolly", 24, 0, 18, 1, "back", 0, 0, -24 },
			{ "jelly/lamplight_lamp_on", 0, 2, 28, 1.6, "back", 0, 10, 8 },
		},
		groves = {
			{ "jelly/cane", -48, -34, 0, 1.1, 5 },
			{ "jelly/lolly", 48, -36, 90, 1.1, 5 },
			{ "jelly/cherry", -56, 6, 0, 0.9, 4 },
		},
	},
}
