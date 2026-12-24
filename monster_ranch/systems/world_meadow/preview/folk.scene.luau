-- The round one, his hill and everybody else, near. python tools/shot.py world_meadow/folk --strip 3 --size 800x450
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_meadow" } }, function() end)
	local Meadow = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldMeadow
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("meadow", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	Kit:Ready(Kit:Names("meadow"), 60)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local made = {}
		for index, row in list do
			made[index] =
				Kit:Put("meadow/" .. row[1], C(0, 900, 0) * row[2], { scale = row[3] or 1, shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 900, 0), look + V(0, 900, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local Sheep = out:require(Meadow.Sheep)
	local sheep = Sheep.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return C(0, 900, 0)
		end,
	}, 1)
	local home = C(0, 900, 0)
	Sheep.Pose(sheep, home * turn(0, 14, 0), { look = "shy", corners = 0 })
	shot("a perfectly normal cube", {}, V(0, 14, 120), V(0, 0, 0), 44)
	Sheep.Pose(sheep, home * turn(0, -10, 0), { look = "shy", corners = 0.3 })
	shot("oops", {}, V(0, 14, 130), V(0, 0, 0), 44)
	Sheep.Pose(sheep, home * turn(-6, 16, 18), { look = "joy", corners = false })
	shot("he can roll", {}, V(0, 10, 110), V(0, 0, 0), 44)
	Sheep.Pose(sheep, home * C(0, 61 + 29, 0), { look = "shy", corners = 0 })
	shot("his hill", { { "hill", turn(0, 20, 0) } }, V(0, 100, 210), V(0, 36, 0), 50)
	Sheep.Pose(sheep, C(0, -4000, 0), { look = "shy", corners = false })
	shot("cow, hen, lamb, mole", {
		{ "cow", C(-26, 0, 0) * turn(0, 26, 0) },
		{ "hen", C(-7, 0, 6) * turn(0, 12, 0) },
		{ "lamb", C(9, 0, 0) * turn(0, -12, 0) },
		{ "mole", C(28, 0, 0) * turn(0, -18, 0) },
	}, V(2, 16, 58), V(2, 8, 0), 48)
	shot("isle, mill, cloud", {
		{ "isle", C(-52, -8, 0) * turn(0, 18, 0) },
		{ "mill", C(16, -22, -10) * turn(0, -8, 0) },
		{ "sails", C(16, -22, -10) * turn(0, -8, 0) * C(0, 36, 15.4) * turn(0, 0, 22) },
		{ "cloud", C(58, 22, 0) * turn(0, -14, 0) },
	}, V(0, 24, 140), V(4, 4, 0), 50)
	shot("mine, house", {
		{ "mine", C(-38, -8, 0) * turn(0, 20, 0) },
		{ "house", C(38, -8, 0) * turn(0, -18, 0) },
	}, V(0, 30, 128), V(0, 4, 0), 50)
	shot("pond, pig, arch", {
		{ "arch", C(0, -14, -60) },
		{ "pond", C(-30, -8, 0) * turn(0, 14, 0) },
		{ "pig", C(34, -10, 10) * turn(0, -24, 0), 1.8 },
	}, V(0, 30, 128), V(0, 6, 0), 50)
	shot("mountain", { { "mountain", turn(0, 12, 0) } }, V(0, 40, 190), V(0, 20, 0), 48)
	shot("floor, from below", {
		{ "turf", C(-24, 0, 0) * turn(-58, 180, 0) },
		{ "turf_open", C(24, 0, 0) * turn(-58, 180, 0) },
	}, V(0, 0, 78), V(0, 4, 0), 50)
	shot("star, ring, glow, bee, nest, log", {
		{ "star", C(-9, 4, 2) * turn(0, 14, 0), 1.4 },
		{ "ring", C(10, 4, 0) * turn(0, -10, 0) },
		{ "glow", C(9, -7, 0) * turn(0, -10, 0), 0.9 },
		{ "bee", C(-9, -4, 0) * turn(0, 24, 0) },
		{ "nest", C(0, -8, 2) * turn(14, 20, 0) },
		{ "log", C(0, 6, -6) * turn(20, 20, 0), 0.5 },
	}, V(0, 0, 30), V(0, 0, 0), 50)
end
