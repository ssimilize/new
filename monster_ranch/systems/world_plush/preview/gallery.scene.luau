-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_plush/gallery --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			names[index] = "plush/" .. row[1]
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
	s.Core.Stage.World("plush", 0)
	local V = Vector3.new
	shot("tower", {
		{ "tower", -55, -50 },
		{ "tower_smile", -55, -50 },
		{ "tower", 60, -50 },
		{ "tower_nap", 60, -50 },
		{ "knitting", 170, -20 },
		{ "needle", 150, 30, 0, 0 },
	}, V(60, -30, 230), V(60, 5, 0), 60)
	shot("quilt from above", {
		{ "quilt", -80, 0, 0 },
		{ "quilt_heart", 80, 0, 0 },
		{ "quilt_in", 0, 0, -160 },
	}, V(0, 170, 190), V(0, 0, -20), 70)
	shot("quilt from below", {
		{ "quilt", -150, 0, 0 },
		{ "zip_in", 0, 0, 0 },
		{ "zip_out", 0, 0, 0 },
		{ "slider", 50, 0, 0 },
		{ "quilt_heart", 150, 0, 0 },
	}, V(0, -170, 120), V(0, 0, -10), 70)
	shot("zip open", {
		{ "zip_in", 0, 0, -34 },
		{ "zip_out", 0, 0, 34 },
		{ "slider", -60, 0, 0 },
	}, V(0, -110, 80), V(0, 0, 0), 70)
	shot("islands", {
		{ "isle_hat", -48 },
		{ "isle_cap", 0 },
		{ "isle_stool", 50 },
		{ "tree", -52, 0, -4 },
		{ "flowers", -40, 0, 8 },
		{ "spool", 0, 0, -2 },
		{ "cloud", 22, 30, -20 },
		{ "bunny", 50, 0, 6 },
	}, V(0, -26, 92), V(0, -4, 0), 66)
	shot(
		"far things",
		{ { "hill", -80, 0, 0, 20 }, { "sun", 50, 20, 0, -12 }, { "lamp", 130, 0, 20, -20, 1.4 } },
		V(20, 0, 190),
		V(20, 12, 0),
		66
	)
	shot("folk", {
		{ "sheep", -24, 10, 0, 25 },
		{ "bunny", -5, 0, 0, 10 },
		{ "elephant", 10, 0, 0, 25 },
		{ "pincushion", 25, 0, 0, 30 },
		{ "owl", 38, 0, 2 },
	}, V(8, 9, 46), V(8, 8, 0), 62)
	shot("more folk", {
		{ "caterpillar", -20, 0, 0, 40 },
		{ "octopus", 0, 10, 0 },
		{ "mouse", 13, 0, 0 },
		{ "moth", 28, 8, 0, -10 },
		{ "duck", 42, 0, 0, -30 },
	}, V(8, 9, 46), V(9, 8, 0), 62)
	shot("whale, sock, needle", {
		{ "whale", -24, 14, 0, 40 },
		{ "sock", 14, 8, 10 },
		{ "big_needle", 40, 14, -50, 205, 0.6 },
		{ "stitch", 60, -20, -60 },
	}, V(10, 8, 78), V(10, 8, 0), 62)
	shot("bear", {
		{ "bear", -100, 0, 0, 14 },
		{ "bear_awake", -100, 0, 0, 14 },
		{ "bear", 90, 0, 0, -6 },
		{ "bear_happy", 90, 0, 0, -6 },
		{ "bear_arm", 146, 14, -30, 0 },
	}, V(0, -10, 290), V(0, 14, 0), 62)
	shot(
		"washing machine",
		{ { "washer", -60, 0, 0, 16 }, { "drum", 100, 0, -40, 30 }, { "mobile", 40, 110, 40 } },
		V(20, 0, 230),
		V(20, 14, 0),
		62
	)
	shot("sleeper", {
		{ "sleeper", -30, 0, 0 },
		{ "sleeper_wake", -30, 0, 0 },
		{ "tangle", 110, 50, 60, 0, 4 },
		{ "foot", 90, -30, 0, 10 },
		{ "foot", 144, -30, 0, -10 },
	}, V(30, 10, 260), V(30, 10, 0), 62)
	shot("the dark, the cat", {
		{ "shadow", -110, -50, 0 },
		{ "lamp", -20, -20, 0 },
		{ "cat", 70, 0, 0 },
		{ "paw", 130, 0, 30 },
		{ "yarn", 20, 30, 30, 0, 4 },
		{ "string", 0, -40, 0, 70 },
	}, V(10, 0, 220), V(10, 0, 0), 62)
end
