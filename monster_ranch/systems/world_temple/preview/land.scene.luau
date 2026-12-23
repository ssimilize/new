-- The things of the Temple of the Winds, a few at a time. python tools/shot.py world_temple/land --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("temple", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local V = Vector3.new
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			names[index] = "temple/" .. row[1]
		end
		Kit:Ready(names, 60)
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(math.rad(row[7] or 0), math.rad(row[5] or 0), 0)
			made[index] = Kit:Put(names[index], cframe, { scale = row[6], shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 300, 0), look + V(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	shot(
		"tower",
		{ { "storey_look", -45, 0, 0, 10 }, { "storey_game", 45, 0, 0, 10 } },
		V(0, 6, 165),
		V(0, 30, 0),
		45
	)
	shot("throne", {
		{ "throne", 0, 0, 0, 16 },
		{ "hamster", 0.9, 48.5, 4, 16, 1.6 },
		{ "thunder", 0.9, 56.8, 4, 16, 1.6 },
	}, V(0, 40, 170), V(0, 55, 0), 45)
	shot(
		"near",
		{ { "isle", -13, 0, 0, 0 }, { "laurel", 14, -4, 0, 0 }, { "leaf", 28, -8, 0, 0, 0.7 } },
		V(0, 10, 62),
		V(0, 2, 0),
		45
	)
	shot(
		"far",
		{ { "long", -70, 0, -60, 24 }, { "paw", 42, 0, 0, -8 }, { "ruin", 125, 0, -40, -20 } },
		V(20, 30, 230),
		V(20, 35, 0),
		50
	)
	shot(
		"gate",
		{ { "pillar", -46, 0, 0, 0 }, { "pillar", 46, 0, 0, 0 }, { "gable", 0, 90, 0, 0 } },
		V(0, 30, 160),
		V(0, 62, 0),
		50
	)
	shot("floor", {
		{ "medal_sun", -50, 0, 0, 0 },
		{ "medal_bolt", 50, 0, 0, 0 },
		{ "medal_open", 0, 0, -86, 0 },
		{ "wind", 0, -14, 20, 0 },
	}, V(0, -110, 70), V(0, 0, -18), 60)
	shot("items", {
		{ "star", -11, 4, 2, 14, 1.4 },
		{ "ring", -3, 1, 0, -10 },
		{ "glow", 9, 1, 0, -10 },
		{ "vase", -11, -5, 0, 14 },
		{ "nest", 0, -9, 2, 0 },
		{ "cell", 10, -7, 0, -10 },
	}, V(0, -2, 28), V(0, -1.5, 0), 50)
	shot("board", { { "board", 0, 0, 0, 0 } }, V(0, 24, 36), V(0, 3, 0), 45)
end
