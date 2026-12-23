-- Who lives in the Lost Halls, near. python tools/shot.py world_halls/folk --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("halls", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			names[index] = "halls/" .. row[1]
		end
		Kit:Ready(names, 60)
		for index, row in list do
			made[index] =
				Kit:Put(names[index], C(0, 300, 0) * row[2], { scale = row[3] or 1, shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 300, 0), look + V(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	shot("sock", { { "sock_right", C() } }, V(0, 12, 44), V(2, 11, 0), 40)
	shot("sock, side", { { "sock_right", turn(0, 40, 0) } }, V(0, 16, 44), V(2, 11, 0), 40)
	shot("the pair", {
		{ "glad_left", C(-9, 0, 0) * turn(0, 10, -12) },
		{ "glad_right", C(9, 0, 0) * turn(0, -10, 12) },
	}, V(0, 12, 60), V(0, 11, 0), 45)
	shot("small ones", {
		{ "sock_berry", C(-16, 0, 0) },
		{ "sock_lagoon", C(2, 0, 0) },
		{ "sock_violet", C(14, 0, 0) },
	}, V(0, 14, 62), V(0, 10, 0), 45)
	shot("sock from below", { { "sock_left", C() } }, V(6, -18, 40), V(0, 10, 0), 45)
	shot("lamp", { { "lamp", C() } }, V(0, -6, 62), V(0, 6, 0), 45)
end
