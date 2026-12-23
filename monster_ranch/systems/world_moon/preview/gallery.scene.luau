-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_moon/gallery --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			names[index] = "moon/" .. row[1]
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
	s.Core.Stage.World("moon", 0)
	s:Step(0.5)
	local V = Vector3.new
	shot("the tower", {
		{ "cradle", -55, 0, 0, 0 },
		{ "old_nap", -55, 0 },
		{ "cradle", 50, -20, 0, 20 },
		{ "old_cap", 50, -20 },
		{ "ladder", -2, 40, 40 },
	}, V(0, -40, 170), V(0, 6, 0), 62)
	shot("islands", {
		{ "isle_crater", -36, 0, 0 },
		{ "mole", -36, -1.4, 0, 0, 1.3 },
		{ "isle_shard", 6, 4, 0 },
		{ "lamp", 6, 5, 0, 0, 0.8 },
		{ "isle_biscuit", 46, 0, 0 },
		{ "crystals", -24, 1, 6 },
		{ "rock", 0, 5, 6 },
	}, V(4, -16, 84), V(4, -4, 0), 62)
	shot("islands from above", {
		{ "isle_crater", -36, 0, 0 },
		{ "mole", -36, -1.4, 0, 0, 1.3 },
		{ "isle_shard", 6, 4, 0 },
		{ "lamp", 6, 5, 0, 0, 0.8 },
		{ "isle_biscuit", 46, 0, 0 },
		{ "crystals", -24, 1, 6 },
	}, V(4, 50, 70), V(4, 0, 0), 62)
	shot("folk", {
		{ "hare", -19, 0, 0, 14 },
		{ "hare_glad", -11, 0, 0, 0 },
		{ "baker", -3, 0, 0, 0 },
		{ "goldfish", 5, 0, 0, -10 },
		{ "mole", 13, 0, 0, -10 },
		{ "robot", 21, 0, 0, -16 },
	}, V(1, 6, 30), V(1, 4.6, 0), 62)
	shot("folk in the air", {
		{ "bat", -17, 5, 0, 10 },
		{ "moth", -8, 3, 0, 10 },
		{ "rocket", 4, 4, 0, 40 },
		{ "duck", 24, 0, -6, -24 },
		{ "stuck", -26, 2, 0, 0 },
		{ "dust", 0, -12, -6 },
	}, V(0, -8, 44), V(0, 0, 0), 62)
	shot("the cow", { { "cow", 0, 0, 0, 58 } }, V(0, -24, 84), V(0, 4, 0), 62)
	shot("the oven", {
		{ "oven", -30, 0, 0, 24 },
		{ "fresh", 50, 0, 30, 24 },
		{ "peel", 50, -48, 30, 24 },
		{ "rack", -80, -40, 40, 30 },
		{ "flour", -20, 86, -10 },
	}, V(20, -10, 170), V(10, 4, 0), 62)
	shot("station", { { "station", 0, 0, 0, -10 } }, V(-6, -22, 74), V(-4, 0, 0), 62)
	shot(
		"telescope",
		{ { "scope", 0, 0, 0, -120 }, { "hare", 70, -30, 0, -60, 7 } },
		V(-30, -20, 150),
		V(10, 0, 0),
		62
	)
	shot(
		"floor from below",
		{ { "tile", -70, 60 }, { "tile_bite", 80, 60 }, { "stuck", -80, 62, 10, 0, 2.6 } },
		V(0, -40, 110),
		V(0, 50, -10),
		70
	)
	shot("floor from above", {
		{ "tile", -70, 0 },
		{ "tile_bite", 80, 0 },
		{ "stuck", -80, 2, 10, 0, 2.6 },
		{ "pole", -40, 2, 20 },
		{ "cloth", -34, 21, 20 },
	}, V(0, 60, 130), V(0, 0, 0), 62)
end
