-- Who lives in the Temple of the Winds, near. python tools/shot.py world_temple/folk --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("temple", 0)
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
			names[index] = "temple/" .. row[1]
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
	local function god(at: CFrame, scale: number): { any }
		return { { "hamster", at, scale }, { "thunder", at * C(0, 5.2 * scale, 0), scale } }
	end
	local function statue(kind: string, at: CFrame, left: CFrame, right: CFrame, look: { number }): { any }
		return {
			{ "statue_" .. kind, at },
			{ "arm", at * C(-2.2, 5.9, 0.2) * left },
			{ "arm", at * C(2.2, 5.9, 0.2) * right },
			{ "gaze", at * C(look[1], 9 + look[2], 3.2) * turn(-6, 0, 0) },
		}
	end
	local function all(...: { any }): { any }
		local out = {}
		for _, list in { ... } do
			for _, row in list do
				table.insert(out, row)
			end
		end
		return out
	end
	shot("hamster", god(C(), 1), V(0, 6, 24), V(0.5, 7, 0), 45)
	shot("hamster, side", god(turn(0, 50, 0), 1), V(0, 9, 24), V(0.5, 7, 0), 45)
	shot("storm", {
		{ "storm_left", C() },
		{ "storm_right", C() },
	}, V(0, 20, 170), V(0, 45, 0), 45)
	shot(
		"statues",
		all(
			statue("cat", C(-10, 0, 0) * turn(0, 14, 0), turn(-60, 0, -10), turn(0, 0, 20), { 0.25, 0 }),
			statue("bear", C(), turn(-150, 0, -20), turn(-150, 0, 20), { 0, 0.2 }),
			statue("bunny", C(10, 0, 0) * turn(0, -14, 0), turn(0, 0, -20), turn(-90, 0, 0), { -0.25, 0 })
		),
		V(0, 9, 34),
		V(0, 7, 0),
		45
	)
	local p = turn(0, 50, 0)
	shot("pony", {
		{ "pony", p },
		{ "wing", p * C(1.4, 2.2, -0.6) * turn(0, 0, 24) },
		{ "wing", p * C(-1.4, 2.2, -0.6) * turn(0, 0, 180 - 24) },
	}, V(0, 5, 30), V(0, 2, 0), 45)
	local q = turn(0, 10, 0)
	shot("pony, front", {
		{ "pony", q },
		{ "wing", q * C(1.4, 2.2, -0.6) * turn(0, 0, 24) },
		{ "wing", q * C(-1.4, 2.2, -0.6) * turn(0, 0, 180 - 24) },
	}, V(0, 5, 30), V(0, 2, 0), 45)
end
