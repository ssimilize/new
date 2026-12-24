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
	shot("spring and summer", {
		{ "rabbit", -58, 0, 0, 16 },
		{ "bear", 58, 0, 0, -16 },
	}, V(0, 4, 190), V(0, 8, 0), 60)
	shot("autumn and winter", {
		{ "lion", -58, 0, 0, 16 },
		{ "owl", 58, 0, 0, -16 },
	}, V(0, 4, 190), V(0, 4, 0), 60)
	shot("before anybody came", {
		{ "rabbit_sketch", -110, 0, -60 },
		{ "bear_sketch", -38, 0, 0 },
		{ "lion_sketch", 42, 0, 0 },
		{ "owl_sketch", 120, 0, -60 },
	}, V(0, 4, 200), V(0, 4, 0), 62)
	shot("tower", {
		{ "glass", 0, -90 },
		{ "trunk", 0, -90 },
		{ "tip", 105, -50 },
	}, V(0, -70, 210), V(20, -14, 0), 66)
	shot("she who paints", {
		{ "fox_head", -46, 0, 0, 22 },
		{ "fox_body", 60, -60, 0, -14 },
		{ "fox_head", 60, 40, 0, -8, 0.46 },
		{ "stroke", 60, -60, 0, 0, 1, "FF9A2E" },
	}, V(0, 0, 170), V(4, -6, 0), 62)
	shot("palette", {
		{ "palette", 0, 0 },
		{ "film", 0, 0, 91 },
		{ "heap", -80, 3, 10, 40, 1, "FF4A38" },
		{ "heap_face", -80, 3, 10, 40 },
		{ "heap", 74, 3, -40, -20, 1, "3796F2" },
		{ "heap_face", 74, 3, -40, -20 },
		{ "fox_paw", 96, 14, 74, -140 },
	}, V(0, 150, 210), V(0, 0, 10), 62)
	shot(
		"palette from below",
		{ { "palette", 0, 0 }, { "film", 0, 0, 91 } },
		V(0, -130, 210),
		V(0, 0, 10),
		62
	)
	shot("land", {
		{ "isle", -30, 0, 0, 0, 1, "FFB8D4" },
		{ "tree", -39, 1, -4, 0, 1, "FF9CC4" },
		{ "cub", -22, 1.6, 8, 10 },
		{ "isle", 30, 0, 0, 0, 1, "FFC05A" },
		{ "tree", 39, 1, -4, 0, 1, "FF9A3A" },
		{ "hedgehog", 22, 1.6, 8, -10 },
	}, V(0, 4, 84), V(0, 8, 0), 62)
	shot("portraits", { { "lady", -46, 0, 0, 14 }, { "hat", 46, 0, 0, -14 } }, V(0, 0, 140), V(0, 0, 0), 62)
	shot("air", {
		{ "cloud", -26, 0 },
		{ "leaf", 6, 6 },
		{ "crane", 26, 0, 0, 30 },
		{ "crane_wing", 26, 1, 0, 30 },
		{ "crane_wing", 26, 1, 0, 210 },
		{ "firefly", 6, -8 },
	}, V(0, 6, 60), V(0, 0, 0), 60)
	shot("a spring", { { "picture_torn", -62, 0 }, { "picture", 62, 0 } }, V(0, 120, 90), V(0, 0, 0), 60)
	shot("wave", { { "wave", 0, 0 } }, V(0, -20, 170), V(0, 6, 0), 62)
	shot("deer", {
		{ "deer", 0, -80, 0, -30 },
		{ "deer_head", -17, 8, 29.5, -20 },
		{ "antlers_bloom", -17, 20, 29.5, -20 },
		{ "antlers", 90, 0 },
	}, V(20, -10, 150), V(14, 10, 0), 66)
	shot("cat of light", { { "cat_line", 0, 0 } }, V(0, 0, 150), V(0, 0, 0), 62)
end
