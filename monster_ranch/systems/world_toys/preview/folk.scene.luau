-- The toys and the room, near. python tools/shot.py world_toys/folk --strip 3 --size 800x450
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("toys", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	Kit:Ready(Kit:Names("toys"), 60)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local made = {}
		for index, row in list do
			made[index] =
				Kit:Put("toys/" .. row[1], C(0, 900, 0) * row[2], { scale = row[3] or 1, shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 900, 0), look + V(0, 900, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	shot("teddy, robot, duck", {
		{ "teddy", C(-13, 0, 0) * turn(0, 16, 0) },
		{ "teddy_arm", C(-13, 0, 0) * turn(0, 16, 0) * C(3, 6, 0.6) * turn(0, 0, -40) },
		{ "robot", turn(0, -8, 0) },
		{ "robot_arm", turn(0, -8, 0) * C(3.2, 7, 0) * turn(0, 0, -50) },
		{ "duck", C(13, 0, 0) * turn(0, -18, 0) },
	}, V(0, 11, 42), V(0, 7.6, 0), 40)
	local train: { any } = {
		{ "engine", C(0, 0, 0) },
		{ "wagon", C(0, 0, -23) },
		{ "teddy", C(0, 5, -23) },
		{ "puff", C(0, 24, 5) },
	}
	for i = -2, 1 do
		table.insert(train, { "rail", C(0, 0, i * 20) })
	end
	shot("train", train, V(34, 20, 44), V(0, 8, -6), 42)
	shot("plane, balloons", {
		{ "plane", C(-24, -4, 18) * turn(-12, 50, 10), 1.6 },
		{ "balloons", C(12, 6, 0) },
		{ "teddy", C(12, 6 - 31, 0), 0.7 },
	}, V(0, 2, 84), V(-4, -4, 0), 42)
	local function book(at: CFrame, open: number): { any }
		return {
			{ "book_left", at * turn(0, 0, -open) },
			{ "book_right", at * turn(0, 0, open) },
			{ "pop_wave", at * C(0, 4, 40) },
			{ "pop_wave2", at * C(12, 4, 16) },
			{ "pop_wave", at * C(-10, 4, -14) },
			{ "pop_whale", at * C(0, 14, 2) },
			{ "pop_ship", at * C(-58, 8, 28) },
			{ "pop_sun", at * C(56, 52, -36) },
		}
	end
	shot("book", book(turn(0, 0, 0), 0), V(0, 90, 190), V(0, 20, 0), 48)
	shot("book, from its side", book(turn(0, 60, 0), 10), V(0, 60, 190), V(0, 20, 0), 48)
	shot("drums", {
		{ "drum_red", C(-46, 0, 0) },
		{ "drum_blue", C(0, 0, 0) },
		{ "drum_open", C(46, 0, 0) },
	}, V(0, -70, 60), V(0, 0, 0), 50)
	shot("house, stack, mobile", {
		{ "house", C(-66, -40, 0) * turn(0, 22, 0) },
		{ "stack", C(4, -40, 10) * turn(0, 16, 0) },
		{ "mobile", C(62, 10, 0) },
	}, V(0, 0, 170), V(0, 0, 0), 48)
	shot("horse, lamp, cushion", {
		{ "horse", C(-58, -30, 0) * turn(0, 56, 0) },
		{ "lamp", C(20, -34, 0) * turn(0, -10, 0) },
		{ "cushion", C(80, -10, 0) },
	}, V(0, 6, 170), V(8, 0, 0), 48)
	shot("items", {
		{ "star", C(-11, 4, 2) * turn(0, 14, 0), 1.4 },
		{ "ring", C(-3, 1, 0) * turn(0, -10, 0) },
		{ "glow", C(9, 1, 0) * turn(0, -10, 0) },
		{ "jack", C(-11, -5, 0) * turn(0, 14, 0) },
		{ "nest", C(0, -9, 2) },
		{ "cell", C(10, -7, 0) },
	}, V(0, -2, 28), V(0, -1.5, 0), 50)
end
