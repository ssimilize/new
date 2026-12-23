-- The things of the Lost Halls, a few at a time. python tools/shot.py world_halls/land --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("halls", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local V = Vector3.new
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			names[index] = "halls/" .. row[1]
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
	shot("tower", {
		{ "room_hall", 0, 0, 0, 12 },
		{ "room_pool", 0, 60, 0, 40 },
		{ "roof", 0, 120, 0, 20 },
		{ "duck", 0, 131, 0, 30, 1.2 },
	}, V(0, 40, 270), V(0, 80, 0), 45)
	shot("near", {
		{ "nook", -20, 0, 0, -30 },
		{ "sock_berry", -18, 0, 2, 5, 0.7 },
		{ "plant", 12, 0, 0, 0 },
		{ "chair", 28, 0, 0, -30 },
	}, V(0, 12, 70), V(0, 9, 0), 45)
	shot(
		"far",
		{ { "hall", -100, 0, -60, 24 }, { "stair", 30, 0, 0, 150 }, { "spill", 150, 20, -60, -20 } },
		V(20, 30, 290),
		V(20, 40, 0),
		55
	)
	shot("door", {
		{ "frame", 0, 0, 0, 0 },
		{ "leaf_red", -40, 0, 0, 70 },
		{ "leaf_water", 40, 0, 0, 180 },
		{ "lamp", 90, 10, 0, -20, 1.5 },
	}, V(0, 20, 190), V(20, 5, 0), 50)
	shot(
		"corner",
		{ { "corner", 0, 0, 0, 0 }, { "shadow", 5, -60, 5, 0, 1.2 }, { "sock_left", -95, -60, 20, 0, 4.8 } },
		V(-20, 0, 210),
		V(-25, -5, 0),
		50
	)
	shot("line", {
		{ "line", 0, 0, 0, 0 },
		{ "sock_berry", -52, -42, 0, 0, 1.9 },
		{ "sock_lagoon", -26, -45, 0, 0, 1.9 },
		{ "sock_violet", 0, -46, 0, 0, 1.9 },
		{ "sock_lagoon", 26, -45, 0, 0, 1.9 },
		{ "sock_berry", 52, -42, 0, 0, 1.9 },
	}, V(0, -20, 150), V(0, -26, 0), 50)
	shot("floor", {
		{ "pool_smile", -50, 0, 0, 0 },
		{ "pool_ring", 50, 0, 0, 0 },
		{ "pool_open", 0, 0, -92, 0 },
	}, V(0, -110, 70), V(0, 0, -18), 60)
	shot("floor from above", {
		{ "pool_smile", -50, 0, 0, 0 },
		{ "pool_ring", 50, 0, 0, 0 },
		{ "pool_open", 0, 0, -92, 0 },
	}, V(0, 110, 70), V(0, 0, -18), 60)
	shot("items", {
		{ "star", -11, 4, 2, 14, 1.4 },
		{ "ring", -3, 1, 0, -10 },
		{ "glow", 9, 1, 0, -10 },
		{ "dust", -11, -5, 0, 14 },
		{ "nest", 0, -9, 2, 0 },
		{ "cell", 10, -7, 0, -10 },
	}, V(0, -2, 28), V(0, -1.5, 0), 50)
	shot("heart", { { "heart", 0, 0, 0, 20 } }, V(0, 4, 30), V(0, 0, 0), 45)
end
