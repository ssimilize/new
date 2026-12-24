-- Who lives in the Dragon Castles, near. python tools/shot.py world_castle/folk --strip 2 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("castle", 0)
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
			names[index] = "castle/" .. row[1]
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
	local function knight(list: { any }, kind: string, at: CFrame, food: string)
		table.insert(list, { "knight_" .. kind, at })
		local lance = at * C(4.1, 6.4, 2.6) * turn(0, 0, -4)
		table.insert(list, { "lance", lance })
		table.insert(list, { food, lance * C(0, 15.4, 0), 1.3 })
	end
	local list = {}
	knight(list, "cat", C(-9, 0, 0) * turn(0, 12, 0), "mallow")
	knight(list, "bunny", C(8, 0, 0) * turn(0, -12, 0), "mallow_done")
	shot("knights", list, V(0, 14, 44), V(0, 11, 0), 42)
	list = {}
	knight(list, "bunny", turn(0, 40, 0), "mallow")
	shot("knight, near", list, V(0, 11, 26), V(1, 9, 0), 42)
	shot(
		"marshmallows",
		{ { "mallow", C(-3.4, 0, 0) * turn(0, 12, 0) }, { "mallow_done", C(3.4, 0, 0) * turn(0, -12, 0) } },
		V(0, 2, 15),
		V(0, 0, 0),
		42
	)
	local at = turn(0, -32, 0)
	local w = 0.16
	local r, l = at * C(1.7, 1.2, 0) * turn(0, 0, 32), at * C(-1.7, 1.2, 0) * turn(0, 0, 180 - 32)
	shot("baby dragon", {
		{ "baby", at },
		{ "dragon_arm", r, w },
		{ "dragon_hand", r * C(22 * w, 0, 0) * turn(0, 0, -30), w },
		{ "dragon_arm", l, w },
		{ "dragon_hand", l * C(22 * w, 0, 0) * turn(0, 0, 30), w },
	}, V(0, 5, 24), V(0, 2, 0), 42)
	shot(
		"torch",
		{ { "torch", C(-14, 0, 0) }, { "flame", C(9, 6, 0) }, { "flame_hot", C(20, -4, 0) } },
		V(0, -8, 62),
		V(0, 2, 0),
		45
	)
	shot("items", {
		{ "star", C(-11, 4, 2) * turn(0, 14, 0), 1.4 },
		{ "ring", C(-3, 1, 0) * turn(0, -10, 0) },
		{ "glow", C(9, 1, 0) * turn(0, -10, 0) },
		{ "ball", C(-11, -5, 0) * turn(0, 14, 0) },
		{ "nest", C(0, -9, 2) },
		{ "cell", C(10, -7, 0) },
	}, V(0, -2, 28), V(0, -1.5, 0), 50)
end
