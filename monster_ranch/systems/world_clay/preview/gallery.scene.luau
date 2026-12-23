-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_clay/gallery --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			names[index] = "clay/" .. row[1]
			made[index] = Kit:Put(names[index], cframe, { scale = row[6] })
		end
		local avatar = s:Avatar(CFrame.new(eye + (look - eye) * 0.35 + Vector3.new(0, 295, 0)))
		Kit:Ready(names, 60)
		s:Camera(CFrame.lookAt(eye + Vector3.new(0, 300, 0), look + Vector3.new(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		avatar:Destroy()

		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	s.Core.Stage.World("clay", 0)
	local V = Vector3.new
	shot("totem", {
		{ "pot_grump", -100, -50 },
		{ "pot_grin", 0, -50 },
		{ "pot_nap", 100, -50 },
		{ "nap_snore", 100, -50 },
		{ "pot_nap", 230, -50 },
		{ "nap_eyes", 230, -50 },
	}, V(50, -20, 230), V(50, 5, 0), 60)
	shot("wheel from above", {
		{ "wheel", 0, 0, 0 },
		{ "wheel_face", 142, -40, -30, 0 },
		{ "wheel_hole", -142, -40, -30, 0 },
		{ "wheel_in", 0, -1, -150 },
		{ "print", 20, 11, 20 },
	}, V(0, 150, 190), V(0, 0, -20), 70)
	shot("wheel from below", {
		{ "wheel", 0, 0, 0 },
		{ "wheel_face", 142, 0, -30, 0 },
		{ "wheel_hole", -142, 0, -30, 0 },
	}, V(0, -150, 120), V(0, 0, -10), 70)
	shot("islands", {
		{ "isle_slab", -40 },
		{ "isle_pot", 6 },
		{ "cactus", -44, 0, 6 },
		{ "tree", -32, 0, -4 },
		{ "pots", 6, 0, 4 },
		{ "hoodoo", 30, -12, 0 },
		{ "jug", 62, 20, -20 },
	}, V(0, -26, 92), V(10, -6, 0), 62)
	shot(
		"horizon",
		{ { "mesa", -80, 0, 0, 20 }, { "isle_arch", 50, 10, 20, -20 } },
		V(0, 10, 190),
		V(0, 12, 0),
		60
	)
	shot("folk", {
		{ "goat", -22, 0, 0, 20 },
		{ "goat_throw", -12, 0, 0, 20 },
		{ "clod", -5, 9, 0 },
		{ "worm", 3, 0, 0 },
		{ "tortoise", 15, 0, 0, 24 },
		{ "llama", 29, 0, 0, -20 },
		{ "owl", 40, 0, 2 },
	}, V(8, 9, 46), V(9, 8, 0), 62)
	shot("more folk", {
		{ "lizard", -22, 8, 0 },
		{ "dillo", -10, 0, 0, 40 },
		{ "dillo_ball", 1, 4, 0, 20 },
		{ "beetle", 12, 0, 0, 60 },
		{ "bird_up", 24, 12, 0, 30 },
		{ "bird_down", 26, 2, 0, 30 },
		{ "splat", 40, 8, -4 },
	}, V(8, 9, 46), V(9, 7, 0), 62)
	shot("snail, hopper", {
		{ "snail", -18, 14, 0 },
		{ "hop_1", 10, 0, 0 },
		{ "hop_2", 22, 0, 0 },
		{ "hop_3", 34, 0, 0 },
		{ "hop_4", 46, 0, 0 },
	}, V(14, 8, 68), V(14, 8, 0), 62)
	shot(
		"hands",
		{ { "hand", 34, 30, 0 }, { "hand", -34, 30, 0, 180 }, { "mound_2", 0, -80, -60 } },
		V(0, 10, 260),
		V(0, 20, 0),
		62
	)
	shot(
		"mountain",
		{ { "mound_1", -130 }, { "mound_2", 0 }, { "mound_3", 130 } },
		V(0, 60, 280),
		V(0, 70, 0),
		62
	)
	shot("wall", {
		{ "face_1", -110 },
		{ "face_2", 0 },
		{ "face_3", 110 },
		{ "target", 0, -76, 0 },
		{ "thumb", 60, -76, 0, 200 },
	}, V(0, 0, 230), V(0, -14, 0), 62)
	shot(
		"film wheel, pin",
		{ { "zoetrope", -30 }, { "pin", 70, -20, 40, 0, 2 } },
		V(0, 0, 200),
		V(0, 0, 0),
		62
	)
end
