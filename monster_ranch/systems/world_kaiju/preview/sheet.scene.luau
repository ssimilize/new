-- The models of Kaiju Bay, one sheet for each part: WHAT = giants, city, water, air, mask, items.
-- python tools/shot.py world_kaiju/sheet --strip 3 --size 1136x640
local WHAT = "giants"

local V = Vector3.new

-- { name, x, y, z, turn, scale }: the camera looks from +z.
local SHEETS = {
	city = {
		{
			"storeys",
			V(60, 30, 150),
			V(0, 50, 0),
			50,
			{
				{ "storey", 0, 0, 0, 20 },
				{ "window", 0, 0, 0, 20 },
				{ "storey", 0, 50, 0, 20 },
				{ "window_face", 0, 50, 0, 20 },
				{ "rail", 0, 0, 66, 0 },
				{ "loco", 4, 11, 64, -90 },
			},
		},
		{
			"block",
			V(30, 12, 84),
			V(0, 4, 0),
			50,
			{ { "block", 0, 0, 0, 0 }, { "copter", -26, 32, 6, 20 }, { "rotor", -26, 38, 6, 10 } },
		},
		{ "block from below", V(-20, -52, 64), V(0, -4, 0), 50, { { "block", 0, 0, 0, 0 } } },
		{
			"houses",
			V(8, 14, 62),
			V(4, 13, 0),
			50,
			{
				{ "house", -16, 0, 0, 14 },
				{ "roof", -16, 13.6, 0, 14 },
				{ "house", 10, 3, 0, -8 },
				{ "roof", 13, 25, -4, 24 },
				{ "floor", 38, -14, -6, -20, 0.8 },
				{ "floor_top", 38, -1, -6, -20, 0.8 },
			},
		},
	},
	water = {
		{ "pool", V(0, 70, 104), V(0, 0, 0), 50, { { "pool", 0, 0, 0, 0 }, { "ship", 4, 12, -14, 60 } } },
		{
			"pool from below",
			V(0, -100, 50),
			V(0, 0, 0),
			50,
			{ { "pool", 0, 0, 0, 0 }, { "sole", -15, -4.4, 0, -10, 1 }, { "sole", 15, -4.4, 4, 10, 1 } },
		},
		{ "splash", V(0, 40, 120), V(0, 12, 0), 50, { { "splash", 0, 0, 0, 0 } } },
	},
	mask = {
		{
			"in front",
			V(0, 2, 74),
			V(0, 2, 0),
			52,
			{ { "mask", 0, 5, 0, 0 }, { "mask_jaw", 0, -4, 0, 0 } },
		},
		{
			"open",
			V(20, -6, 78),
			V(0, 0, 0),
			56,
			{
				{ "mask", 0, 15, 0, 0 },
				{ "mask_jaw", 0, -13, 0, 0 },
				{ "cat", 0, -14, -30, 0, 1.2 },
				{ "face_happy", 0, -14, -30, 0, 1.2 },
			},
		},
		{
			"behind",
			V(-24, 4, -78),
			V(0, 0, 0),
			56,
			{ { "mask", 0, 12, 0, 0 }, { "mask_jaw", 0, -10, 0, 0 } },
		},
	},
	air = {
		{
			"copter and train",
			V(6, 6, 44),
			V(3, 3, 0),
			50,
			{
				{ "copter", -13, 6, 0, 24 },
				{ "rotor", -13, 12, 0, 10 },
				{ "loco", 7, -6, 4, -30 },
				{ "wagon", 15, -6, -7, -30 },
				{ "ship", 16, 10, 0, -40 },
			},
		},
		{
			"loop",
			V(0, 0, 100),
			V(0, 0, 0),
			56,
			{ { "loop", 0, 0, 0, 0 }, { "loco", 0, -34, 0, 90 }, { "wagon", -16, -32, 0, 90 } },
		},
	},
	items = {
		{
			"items",
			V(0, 0, 27),
			V(0, 0, 0),
			50,
			{
				{ "star", -14, 5, 0, 0 },
				{ "ring", -6, 4, 0, 0 },
				{ "glow", 5, 4.6, 0, 0 },
				{ "cell", 15, 4, 0, 0, 0.8 },
				{ "hazard", -13, -5, 0, 10 },
				{ "ball", -5, -6, 0, 0 },
				{ "nest", 4, -8, 0, 20 },
				{ "star", 13, -6, 0, 24 },
			},
		},
	},
	giants = {
		{
			"all three",
			V(0, 14, 74),
			V(0, 11, 0),
			44,
			{
				{ "cat", -25, 0, 0, 14 },
				{ "face_happy", -25, 0, 0, 14 },
				{ "cat_arm", -25 - 5.6, 10, 2.4, 14 },
				{ "bun", 0, 0, 0, 0 },
				{ "face_gasp", 0, 0, 0, 0 },
				{ "duck", 25, 0, 0, -14 },
				{ "face_beak", 25, 0, 0, -14 },
				{ "duck_arm", 25 + 5.6, 10, 2.4, -14 },
			},
		},
		{ "near", V(9, 14, 34), V(0, 12, 0), 48, { { "cat", 0, 0, 0, 0 }, { "face_ah", 0, 0, 0, 0 } } },
		{
			"from behind and below",
			V(-26, -14, 60),
			V(0, 11, 0),
			44,
			{
				{ "bun", -16, 0, 0, 200 },
				{ "duck", 16, 0, 0, 40 },
				{ "face_beak", 16, 0, 0, 40 },
				{ "sole", 0, -6, 6, 0 },
			},
		},
	},
}

return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("kaiju", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local HIGH = V(0, 300, 0)
	for _, sheet in SHEETS[WHAT] do
		local names, made = {}, {}
		for index, row in sheet[5] do
			names[index] = "kaiju/" .. row[1]
			made[index] = Kit:Put(
				names[index],
				CFrame.new(V(row[2], row[3], row[4]) + HIGH) * CFrame.Angles(0, math.rad(row[5] or 0), 0),
				{ scale = row[6] or 1, shadow = false, colour = row[7] }
			)
		end
		Kit:Ready(names, 60)
		s:Camera(CFrame.lookAt(sheet[2] + HIGH, sheet[3] + HIGH), sheet[4])
		s:Step(0.2)
		s:Shot(sheet[1])
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
end
