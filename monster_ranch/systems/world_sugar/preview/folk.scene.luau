-- The king, his people and his land, near. python tools/shot.py world_sugar/folk --strip 3 --size 800x450
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("sugar", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	Kit:Ready(Kit:Names("sugar"), 60)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local made = {}
		for index, row in list do
			made[index] =
				Kit:Put("sugar/" .. row[1], C(0, 900, 0) * row[2], { scale = row[3] or 1, shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 900, 0), look + V(0, 900, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local function king(at: CFrame, look: string): { any }
		return {
			{ "king_plate", at },
			{ "king", at },
			{ "king_" .. look, at },
			{ "king_crown", at * C(0, 41.6, 0) },
			{ "cherry", at * C(0, 55, 0) },
			{ "king_arm", at * C(-23.4, 17, 9) * turn(0, -41, 0) * turn(-8, 0, 0) },
			{ "king_arm", at * C(23.4, 17, 9) * turn(0, 41, 0) * turn(-32, 0, 0) },
			{
				"king_sceptre",
				at * C(23.4, 17, 9) * turn(0, 41, 0) * turn(-32, 0, 0) * C(0.6, 0.4, 16) * turn(30, 0, -9),
			},
		}
	end
	shot("king, stern", king(turn(0, 0, 0), "stern"), V(0, 30, 110), V(0, 28, 0), 40)
	shot("king, laughing", king(turn(0, -24, 0), "laugh"), V(0, 6, 110), V(0, 28, 0), 40)
	shot("guard, captain", {
		{ "guard", C(-15, 0, 0) * turn(0, 14, 0) },
		{ "captain", C(4, 0, 6) * turn(0, -6, 0) },
		{ "cupcake", C(22, 8, 0) * turn(0, -16, 0) },
	}, V(0, 14, 58), V(2, 12.6, 0), 42)
	shot("cake without a cherry", {
		{ "cake", C(-42, 0, 0) },
		{ "cake_sad", C(-42, 0, 0) },
		{ "cake", C(42, 0, 0) },
		{ "cake_happy", C(42, 0, 0) },
		{ "cherry", C(42, 37, 0), 1.3 },
	}, V(0, 40, 150), V(0, 20, 0), 46)
	shot("cone, lollipops, macaroons", {
		{ "cone", C(-34, -30, 0) },
		{ "pops", C(4, -22, 10) },
		{ "macaroons", C(42, -22, 0) },
	}, V(0, 4, 108), V(2, 2, 0), 44)
	shot("castle, hill, cliff", {
		{ "castle", C(-96, -40, 0) * turn(0, 12, 0) },
		{ "hill", C(4, -40, 40) },
		{ "cliff", C(92, -30, 0) * turn(0, -16, 0) },
	}, V(0, 30, 250), V(0, 6, 0), 46)
	shot("floor", {
		{ "cookie", C(-46, 0, 0) },
		{ "doughnut", C(0, 0, 0) },
		{ "cookie_open", C(46, 0, 0) },
	}, V(0, -70, 60), V(0, 0, 0), 50)
	local river: { any } = {
		{ "boat", C(-34, 0, 0) * turn(0, 50, 0), 1.6 },
		{ "captain", C(-34, 3, 0) * turn(0, 50, 0) * C(0, 0, 4), 1.2 },
		{ "dollop", C(44, 8, 10), 2 },
		{ "tier", C(80, -20, -20) },
	}
	for i = 0, 1 do
		table.insert(river, { "fall", C(10, -60 + i * 98, -20) })
	end
	for i = 0, 2 do
		table.insert(river, { "rainbow", C(-60 + i * 20, 34, -10) * turn(0, 90, 0) })
	end
	shot("boat, fall, rainbow", river, V(0, 16, 140), V(4, 6, 0), 48)
	shot("items", {
		{ "star", C(-11, 4, 2) * turn(0, 14, 0), 1.4 },
		{ "ring", C(-3, 1, 0) * turn(0, -10, 0) },
		{ "glow", C(9, 1, 0) * turn(0, -10, 0) },
		{ "broccoli", C(-11, -5, 0) * turn(0, 14, 0) },
		{ "nest", C(0, -9, 2) },
		{ "cell", C(10, -7, 0) },
	}, V(0, -2, 28), V(0, -1.5, 0), 50)
end
