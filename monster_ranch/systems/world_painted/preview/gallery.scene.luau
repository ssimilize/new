-- Everything this world is made of, a few at a time. python tools/shot.py world_painted/gallery --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local V = Vector3.new
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			names[index] = "painted/" .. row[1]
			made[index] = Kit:Put(
				names[index],
				cframe,
				{ scale = row[6], colour = row[7] and Color3.fromHex(row[7]), shadow = false }
			)
		end
		Kit:Ready(names, 60)
		s:Camera(CFrame.lookAt(eye + V(0, 300, 0), look + V(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	s.Core.Stage.World("painted", 0)
	s:Step(3)
	shot("what flies towards one", {
		{ "star", -20, 6 },
		{ "ring", -4, 6 },
		{ "glow", 14, 6 },
		{ "blot", -18, -9 },
		{ "nest", -2, -11 },
		{ "cell", 15, -9 },
	}, V(0, 0, 40), V(0, 0, 0), 60)
	shot("tower", {
		{ "glass", 0, -90 },
		{ "trunk", 0, -90 },
		{ "crown_spring", 0, 10 },
		{ "crown_autumn", -110, 0 },
		{ "tip", 105, -50 },
	}, V(0, -70, 210), V(0, -14, 0), 66)
	shot(
		"the hole",
		{ { "canvas_torn", -62, 60 }, { "cloud", 40, 40 }, { "leaf", 75, 46 }, { "cat_line", 60, 60, -80 } },
		V(0, -60, 100),
		V(0, 45, 0),
		72
	)
	shot(
		"land",
		{ { "hut", -40, 0 }, { "haystack", 0, -4 }, { "cypress", 26, -8 }, { "clock", 50, 6 } },
		V(0, 6, 80),
		V(4, 6, 0),
		62
	)
	shot("crowns", {
		{ "crown_spring", -60, 60 },
		{ "crown_summer", 60, 60 },
		{ "crown_sketch", -60, -20 },
		{ "crown_winter", 60, -20 },
		{ "trunk_sketch", -60, -120 },
	}, V(0, -20, 190), V(0, 22, 0), 58)
	shot(
		"ceiling from below",
		{ { "canvas", -62, 60 }, { "puddle", 62, 60 } },
		V(0, -60, 100),
		V(0, 45, 0),
		72
	)
	shot("from above", { { "picture_torn", -62, 0 }, { "picture", 62, 0 } }, V(0, 120, 90), V(0, 0, 0), 60)
	shot("islands", {
		{ "isle", -46, 0, 0, 0, 1, "FFB8D4" },
		{ "tree", -52, 1, -4, 0, 1, "FF9CC4" },
		{ "bridge", -40, 1, 6 },
		{ "isle_sketch", 0, -4 },
		{ "tree_sketch", -4, -3 },
		{ "isle", 46, 0, 0, 0, 1, "FFB04A" },
		{ "haystack", 46, 1 },
	}, V(0, -14, 90), V(0, 4, 0), 66)
	shot(
		"pictures",
		{ { "portrait_cat", -34, 0 }, { "portrait_dog", 0, 0 }, { "sunflowers", 32, -12 } },
		V(0, -8, 62),
		V(0, 0, 0),
		66
	)
	shot("wave", { { "wave", 0, 0 } }, V(0, -6, 66), V(0, 4, 0), 56)
	shot("folk", {
		{ "owl", -20, 0, 0, 20 },
		{ "fox", -5, 0, 0, 14 },
		{ "hedgehog", 22, 0, 0, -16 },
	}, V(0, 8, 42), V(1, 8, 0), 62)
	shot("folk 2", {
		{ "snail", -20, 0, 0, 40 },
		{ "caterpillar", -5, 0, 0, 40 },
		{ "frog", 8, 0 },
		{ "mouse", 21, 3, 0, -40 },
		{ "crane", 0, 18, 0, 50 },
		{ "crane_wing", 0, 19, 0, 50 },
	}, V(0, 9, 42), V(1, 9, 0), 62)
	shot(
		"brush",
		{ { "brush", 0, -60 }, { "stroke", -40, 0, 0, 0, 1, "3E86D8" }, { "firefly", 12, 0, 30 } },
		V(0, 0, 120),
		V(0, 0, 0),
		66
	)
	shot("deer", {
		{ "deer", 0, -80, 0, -30 },
		{ "deer_head", -17, 8, 29.5, -20 },
		{ "antlers_bloom", -17, 20, 29.5, -20 },
		{ "antlers", 90, 0 },
	}, V(20, -10, 150), V(14, 10, 0), 66)
	shot(
		"lake from below",
		{ { "lake", 0, 0 }, { "lake_town", 0, 0 }, { "lake_cubes", 0, 0 } },
		V(0, -60, 110),
		V(0, -6, 0),
		66
	)
	shot(
		"lake from above",
		{ { "lake", 0, 0 }, { "lake_town", 0, 0 }, { "lake_cubes", 0, 0 } },
		V(0, 70, 100),
		V(0, 4, 0),
		66
	)
end
