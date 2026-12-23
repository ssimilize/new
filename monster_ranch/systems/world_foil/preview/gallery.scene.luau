-- Everything this world is made of, a few at a time. python tools/shot.py world_foil/gallery --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local V = Vector3.new
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			names[index] = "foil/" .. row[1]
			made[index] = Kit:Put(names[index], cframe, { scale = row[6] })
		end
		Kit:Ready(names, 60)
		s:Camera(CFrame.lookAt(eye + V(0, 300, 0), look + V(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	s.Core.Stage.World("foil", 0)
	s:Step(3)
	shot(
		"heads",
		{ { "head_cat", -30 }, { "head_bear", 0 }, { "head_bunny", 30 } },
		V(0, 0, 70),
		V(0, 3, 0),
		60
	)
	shot("tower from below", {
		{ "mast", 0, -60 },
		{ "mast", 0, 40, 0, -120 },
		{ "head_cat", 0, 10, 17 },
		{ "puck", 0, -20 },
		{ "bell", 0, 190 },
	}, V(60, -60, 90), V(0, 40, 0), 70)
	shot("bell", { { "bell", 0, 60 } }, V(0, -10, 100), V(0, 28, 0), 62)
	shot("foot", { { "foot", 0 }, { "mast", 0, 20 }, { "puck", 0, 45 } }, V(40, 60, 150), V(0, 35, 0), 60)
	shot("ceiling from below", {
		{ "lost", -62, 60 },
		{ "canopy", 62, 60 },
		{ "unicorn", 40, 60, 10, 80 },
		{ "unicorn", 80, 60, 12, 100 },
	}, V(0, -60, 100), V(0, 45, 0), 72)
	shot("the hole", { { "lost_hole", 0, 60 } }, V(0, -50, 60), V(0, 50, 0), 70)
	shot("ceiling from above", { { "lost", -62, 0 }, { "canopy", 62, 0 } }, V(0, 120, 90), V(0, 0, 0), 60)
	shot(
		"claw, unicorn",
		{ { "claw", -20, 40 }, { "unicorn", 14, 26, 0, 40 } },
		V(0, -10, 70),
		V(0, 0, 0),
		62
	)
	shot("islands", {
		{ "isle_tent", -40, 0 },
		{ "popcorn", 0, -10 },
		{ "swing", 50, 16 },
		{ "gallery", 0, 34, -20 },
	}, V(0, -20, 90), V(4, 6, 0), 66)
	shot("hanging things", {
		{ "heart", -34, 6 },
		{ "garland", 0, 44, -10 },
		{ "floss", 0, 4 },
		{ "blimp", 40, 4, 0, -40 },
	}, V(0, -14, 84), V(0, 8, 0), 66)
	shot("folk 1", {
		{ "dog", -22, 0, 0, 24 },
		{ "giraffe", -9, 0, -4, 20 },
		{ "elephant", 6, 0, 0, -20 },
		{ "bunny", 19, 0, 0, -10 },
	}, V(0, 10, 44), V(-1, 10, 0), 62)
	shot("folk 2", {
		{ "octopus", -26, 16 },
		{ "teacup", -8, 4, 4 },
		{ "goldfish", 8, 26, -4, 30 },
		{ "lion", 22, 2 },
		{ "moth", 8, 0, 8 },
	}, V(0, 6, 46), V(-1, 10, 0), 64)
	shot(
		"wheel",
		{ { "wheel", 0, 0 }, { "head_cat", 88, 0 }, { "head_bear", 44, 76 }, { "head_bunny", -44, 76 } },
		V(50, -90, 170),
		V(0, 0, 0),
		66
	)
	shot(
		"ball",
		{ { "ball", 30, 0 }, { "ball", -30, 0, 0, 180 }, { "beam", 60, 40, 0, 50 } },
		V(0, -30, 130),
		V(0, 0, 0),
		66
	)
	shot("train", {
		{ "rail", -8, 0, 0, 90 },
		{ "rail", 24, 0, 0, 90 },
		{ "car", 0, 0.4, 0, 60 },
		{ "car", 13, 0.4, 0, 60 },
	}, V(0, 4, 40), V(4, 3, 0), 62)
	shot(
		"diva",
		{ { "diva", 0, 0 }, { "diva_jaw", 0, 12, 4 }, { "cannon", 60, 10, 0, -50 } },
		V(20, 0, 100),
		V(22, 12, 0),
		66
	)
end
