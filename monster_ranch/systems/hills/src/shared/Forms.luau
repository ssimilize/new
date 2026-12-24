--[[
	Forms: how each Hill lies there (Form.luau says what the words mean), and where its loose parts are, in its own frame (front +z).

	  head, ears, paws    CFrames as { x, y, z, turn about x, y, z in degrees }
	  groves              what grows on it: { recipe, x, z, turn, scale }
	  rings              rows of one thing round it: { recipe, height, from, to (degrees, 90 = front), how many, scale }
	  load                and is still there when it stands: { recipe, x, y, z from the anchor, scale, anchor of the puppet ("back"), turn }
]]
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
			{ "toon/lolly", -40, -2, 0, 1.3 },
			{ "toon/lolly", 41, -2, 6, 1.5 },
			{ "toon/lolly", 38, -3, 30, 1.2 },
			{ "toon/cottage", -36, 0, 26, 0.7, "back", 240 },
		},
		mill = { -26, -58, 24, 0.42, -20 }, -- x, z, turn, scale, sunk (its origin is the hub)
		groves = {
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
			{ "toon/sunflower", -14, 3, 8, 1.5 },
			{ "toon/sunflower", 12, 3, 14, 1.3 },
			{ "toon/cottage", 0, 4, 24, 0.7 },
			{ "toon/sunflower", -8, 3, 38, 1.4 },
			{ "toon/lolly", 14, 3, 34, 1.3 },
		},
		rings = {
			{ "toon/posy_bed", 24, 196, 344, 7, 1.15 },
			{ "toon/posy_bed", 24, 148, 176, 2, 1.15 },
			{ "toon/posy_bed", 24, 4, 32, 2, 1.15 },
			{ "toon/posy_bed", 44, 176, 364, 7, 1 },
			{ "toon/posy_bed", 60, 200, 340, 4, 0.9 },
		},
		groves = {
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
			{ "toon/sunflower", 70, -34, 60, 1.3 },
			{ "toon/cottage", -4, -30, 180, 0.7, 6 },
			{ "toon/lolly", 56, -62, 0, 1.3 },
			{ "toon/lolly", -62, -58, 90, 1.4 },
		},
	},
}
