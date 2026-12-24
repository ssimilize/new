-- The professor, his class and the school, near. python tools/shot.py world_academy/folk --strip 3 --size 800x450
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_academy" } }, function() end)
	local Academy = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldAcademy
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("academy", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	Kit:Ready(Kit:Names("academy"), 60)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local made = {}
		for index, row in list do
			made[index] =
				Kit:Put("academy/" .. row[1], C(0, 900, 0) * row[2], { scale = row[3] or 1, shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 900, 0), look + V(0, 900, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local Owl = out:require(Academy.Owl)
	local owl = Owl.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return C(0, 900, 0)
		end,
	}, 1)
	local home = C(0, 900, 0)
	Owl.Pose(owl, home * turn(0, 14, 0), { look = "sleep", nod = 1, bubble = 1 })
	shot("the professor teaches", {}, V(0, 34, 110), V(0, 26, 0), 44)
	Owl.Pose(owl, home * turn(0, -8, 0), { look = "wide", wings = 0.8, hat = 0.4 })
	shot("WHO?", {}, V(0, 34, 120), V(0, 28, 0), 46)
	Owl.Pose(owl, home * turn(0, 12, 0), { teapot = true })
	shot("teapot", {}, V(0, 34, 110), V(0, 24, 0), 46)
	Owl.Pose(owl, home * C(0, 92 * 0.6, 0) * turn(0, 20, 0), { look = "sleep", nod = 0.8, bubble = 0.7 })
	shot("on his books", { { "books", turn(0, 20, 0), 0.6 } }, V(0, 80, 190), V(0, 50, 0), 46)
	Owl.Pose(owl, C(0, -4000, 0), { look = "sleep" })
	shot("pupils, librarian, a book", {
		{ "pupil", C(-22, 0, 0) * turn(0, 14, 0) },
		{ "pupil_two", C(-5, 0, 0) * turn(0, 4, 0) },
		{ "librarian", C(11, 0, 2) * turn(0, -8, 0) },
		{ "book_left", C(29, 9, 0) * turn(-34, -20, 0) * turn(0, 0, -24), 0.7 },
		{ "book_right", C(29, 9, 0) * turn(-34, -20, 0) * turn(0, 0, 24), 0.7 },
	}, V(2, 13, 56), V(2, 8, 0), 46)
	shot("stairs, shelf, globe, candle", {
		{ "stairs", C(-48, -20, 0) * turn(0, 24, 0) },
		{ "shelf", C(4, -16, 0) * turn(0, 10, 0) },
		{ "globe", C(42, 6, 0) * turn(0, -10, 0) },
		{ "candle", C(64, -14, 10) * turn(0, -20, 0), 1.6 },
	}, V(4, 16, 130), V(4, 0, 0), 50)
	shot("the school", { { "school", turn(0, 12, 0) } }, V(0, 50, 190), V(0, 26, 0), 48)
	shot("the floor, from below", {
		{ "window", C(-48, 0, 0) * turn(-58, 180, 0) },
		{ "ball", C(0, 0, 0) },
		{ "window_open", C(46, 0, 0) * turn(-58, 180, 0) },
	}, V(0, 0, 100), V(0, 4, 0), 50)
	shot("star, ring, glow, frog, nest, broom", {
		{ "star", C(-9, 4, 2) * turn(0, 14, 0), 1.4 },
		{ "ring", C(10, 4, 0) * turn(0, -10, 0) },
		{ "glow", C(9, -7, 0) * turn(0, -10, 0), 0.9 },
		{ "frog", C(-9, -4, 0) * turn(0, 24, 0) },
		{ "nest", C(0, -8, 2) * turn(14, 20, 0) },
		{ "broom", C(-2, 7, -4) * turn(10, 70, 0), 0.4 },
	}, V(0, 0, 30), V(0, 0, 0), 50)
end
