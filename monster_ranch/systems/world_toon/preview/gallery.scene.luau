-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_toon/gallery --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			names[index] = "toon/" .. row[1]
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
	local V = Vector3.new
	shot(
		"beanstalk",
		{ { "stalk", 0, -30 }, { "knot", 0, 70 }, { "knot_nap", -70, 20 }, { "leaf", 40, 10, 0, 60 } },
		V(0, -20, 150),
		V(0, 25, 0),
		60
	)
	shot(
		"grandpa",
		{ { "grandpa", 0, 26, 0 }, { "roots", 0, 0 }, { "plaza", 0, 0, 0, 0 }, { "plaza", 0, 0, 0, 90 } },
		V(50, 20, 150),
		V(0, 25, 0),
		55
	)
	shot("islands", {
		{ "isle_root", -36 },
		{ "isle_lamp", 10 },
		{ "isle_fall", 70, 10, -20 },
		{ "lolly", -34, 2, 4 },
		{ "lolly", 12, 1, -4, 40, 0.7 },
	}, V(0, -30, 90), V(14, -8, 0), 62)
	shot("the dog's head", {
		{ "dog_head", 0, 0, 0 },
		{ "dog_ear", -74, 138, -6, -63 },
		{ "dog_ear", 74, 138, -6, 63 },
		{ "dog_paw", -152, 0, 84 },
		{ "dog_paw", 152, 0, 84 },
		{ "grove", 0, 0, 260 },
	}, V(0, 60, 560), V(0, 60, 0), 50)
	shot("all of him", { { "dog", 0, 0, 0 } }, V(0, 1500, 1300), V(0, 0, 60), 62)
	shot("giants of the meadow", {
		{ "sleeper", 60, 0, -20 },
		{ "dog_tail", -160, 0, -80, 60 },
		{ "dog_tag", -40, 40, 60 },
	}, V(0, 30, 330), V(30, 20, 0), 62)
	shot("cloud, ground", {
		{ "puffy", -20, 18, 0 },
		{ "patch", 10, 0, 0 },
		{ "flowers", 0, 0.3, 22 },
		{ "flowers", 20, 0.3, 10, 80, 1.4 },
		{ "steps", 40, 0, 10, 30 },
		{ "lolly", 26, 0, -14 },
	}, V(6, 14, 66), V(6, 6, 0), 62)
	shot(
		"ceiling from below",
		{ { "ceil", -70, 60 }, { "ceil_nap", 60, 60, 0, 180 }, { "ceil_hole", 0, 60, -120 } },
		V(0, -60, 90),
		V(0, 50, -30),
		70
	)
	shot("folk", {
		{ "sheep", -14, 0, 0, 30 },
		{ "goose", -3, 3, 0, 30 },
		{ "goose_wing", 0, 4, 0, 30 },
		{ "frog", 9, 0, 0, 0 },
		{ "snail", 20, 6, 0, 30 },
		{ "balloon", 38, 8, -20 },
	}, V(6, 2, 38), V(8, 2, 0), 62)
	shot("mill", { { "mill", 0 }, { "mill_sails", 0, 0, 0 } }, V(40, -70, 150), V(0, -10, 0), 62)
	shot("laundry", { { "pants", 0, 0, 0 }, { "laundry", 31, 34, -30 } }, V(-10, -30, 150), V(20, 0, 0), 62)
end
