-- Everything this world is made of, a few at a time. python tools/shot.py world_jelly/gallery --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local V = Vector3.new
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			names[index] = "jelly/" .. row[1]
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
	s.Core.Stage.World("jelly", 0)
	s:Step(3)
	shot("what flies towards one", {
		{ "star", -20, 6 },
		{ "ring", -4, 6 },
		{ "glow", 14, 6 },
		{ "wall", -18, -9 },
		{ "nest", -2, -11 },
		{ "cell", 15, -9 },
	}, V(0, 0, 40), V(0, 0, 0), 60)
	shot(
		"frog and axolotl",
		{ { "frog", -46, 0, 0, 16 }, { "axolotl", 46, 0, 0, -16 } },
		V(0, 4, 150),
		V(0, 4, 0),
		60
	)
	shot(
		"hippo and pufferfish",
		{ { "hippo", -46, 0, 0, 16 }, { "puffer", 46, 0, 0, -16 } },
		V(0, 4, 150),
		V(0, 8, 0),
		60
	)
	shot("what the frog has swallowed", {
		{ "plate", 0, -40 },
		{ "mould", 0, -40, 0, 0, 0.98, "A8FF6E" },
		{ "piano", 0, -10, 0, 0, 1.1 },
		{ "keys", -0.4, -10, 19, 0, 1.1 },
		{ "frog", 0, 50 },
	}, V(20, 10, 210), V(0, 10, 0), 60)
	shot("swallowed", {
		{ "fish", -62, 10, 0, 20 },
		{ "sock", -22, 4, 0, 10 },
		{ "piano", 34, -8, 0, 24 },
		{ "keys", 38, -4, 16, 24 },
		{ "duck", 30, -44, 20, -25 },
	}, V(0, -10, 110), V(0, -14, 0), 66)
	shot("medusa from above", {
		{ "bell", 0, 0 },
		{ "gum", 0, -91, 12, 0, 0.8 },
	}, V(0, 0, 230), V(0, 0, 0), 66)
	shot("medusa from below", { { "bell", 0, 0 }, { "bell_light", 0, 0 } }, V(0, -20, -230), V(0, 0, 0), 66)
	shot("her arms, her lids", {
		{ "tentacle", -50, 60, 0, 0, 1, "FF7AC4" },
		{ "ribbon", 0, 64 },
		{ "bell_lids", 90, 30, -20 },
	}, V(20, 0, 170), V(20, 0, 0), 60)
	shot("island", {
		{ "isle_cake", 0, -4 },
		{ "lolly", -8, -1, -4, 20, 1.5 },
		{ "bear", 5, 10.4, 5, 0, 0.42, "FF5678" },
		{ "medusa", -34, 10, 0, 0, 1.5 },
		{ "arms", -34, 10, 0, 0, 1.5 },
		{ "cane", 34, -8, 0, 0, 1.2 },
	}, V(0, 4, 84), V(0, 8, 0), 60)
	shot("bubbles", {
		{ "bubble", -26, 0 },
		{ "tub", -26, -12 },
		{ "bear_glad", -26, 0.6, -0.4, 0, 0.36, "60E25C" },
		{ "bubble", 26, 0 },
		{ "calf", 26, 0, 0, 20, 0.44 },
	}, V(0, 0, 74), V(0, 0, 0), 60)
	shot("cow, octopus, calf", {
		{ "cow", -62, 0, 0, 24 },
		{ "octo", 0, 0, -20, 0, 0.8 },
		{ "calf", 66, 0, 0, -24 },
	}, V(0, 4, 150), V(0, 4, 0), 62)
	shot("pudding and spoon", {
		{ "pudding", -52, 0, 0, 14 },
		{ "pudding_glad", 52, 0, 0, -14 },
		{ "spoon", 0, 20, 30, -20, 0.6 },
	}, V(0, 10, 150), V(0, 10, 0), 66)
	local whale = {
		{ "whale", 0, 0, 0 },
		{ "whale_lid", 0, 36, -96 },
		{ "whale_fin", 60, -20, 10 },
		{ "whale_fin", -60, -20, 10, 180 },
		{ "whale_heart", 0, 38, -30, 0, 0.8 },
		{ "octo", -8, -38, -20, 0, 0.2 },
	}
	for i = 0, 5 do
		table.insert(whale, {
			if i == 2 then "rib_lit" else "rib",
			0,
			0,
			60 - i * 27,
			0,
			({ 1.1, 1.13, 1.12, 1.08, 1, 0.86 })[i + 1],
		})
	end
	shot("whale", whale, V(-90, -30, 260), V(0, 0, 0), 62)
	shot("in the whale", whale, V(0, -3, 60), V(0, 0, 0), 80)
end
