-- The anglerfish, his neighbours and the sea floor, near. python tools/shot.py world_deep/folk --strip 3 --size 800x450
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_deep" } }, function() end)
	local Deep = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldDeep
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("deep", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	Kit:Ready(Kit:Names("deep"), 60)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local made = {}
		for index, row in list do
			made[index] =
				Kit:Put("deep/" .. row[1], C(0, 900, 0) * row[2], { scale = row[3] or 1, shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 900, 0), look + V(0, 900, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local Angler = out:require(Deep.Angler)
	local fish = Angler.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return C(0, 900, 0)
		end,
	}, 1)
	local home = C(0, 900, 0)
	Angler.Pose(fish, home * C(0, 21, 0), { look = "scared", jaw = 0.05 })
	shot("in his bed", { { "bed", C(0, 0, 0) }, { "quilt", C(0, 0, 0) } }, V(0, 34, 112), V(0, 21, 0), 46)
	Angler.Pose(
		fish,
		home * C(0, 20, 0) * turn(0, -16, 0),
		{ look = "scared", jaw = 1, flap = 0.8, swing = 0.2 }
	)
	shot("AAAAH!", {}, V(0, 26, 84), V(0, 22, 0), 46)
	Angler.Pose(
		fish,
		home * C(0, 20, 0) * turn(0, 34, 0),
		{ look = "glad", jaw = 0.4, flap = 0.4, plush = false }
	)
	shot("brave", {}, V(0, 26, 88), V(0, 22, 0), 46)
	Angler.Pose(fish, home * C(0, 20, 0), { look = "scared", dark = true })
	shot("in the dark", {}, V(0, 26, 88), V(0, 22, 0), 46)
	Angler.Pose(fish, C(0, -4000, 0), { look = "scared" })
	shot("shark, smile, arrow", {
		{ "shoal_shark", C(-46, 0, 0) },
		{ "shoal_smile", C(14, 0, 0) },
		{ "shoal_arrow", C(54, 0, 0) },
	}, V(0, 0, 130), V(0, 0, 0), 50)
	shot("jellyfish, seahorse, submarine, puffer", {
		{ "jelly", C(-34, 2, 0) * turn(0, 14, 0) },
		{ "jelly_off", C(-20, 0, 0) * turn(0, 8, 0) },
		{ "seahorse", C(-7, 1, 0) * turn(0, 24, 0) },
		{ "submarine", C(17, -3, 0) * turn(0, -16, 0), 0.8 },
		{ "puffer", C(38, 4, 6) * turn(0, -20, 0), 1.6 },
	}, V(2, 6, 74), V(2, 1, 0), 46)
	shot("whale, vent, clam, coral, kelp", {
		{ "whale", C(-54, -46, 0) * turn(0, 14, 0) },
		{ "vent", C(-14, -30, 0), 1.2 },
		{ "clam", C(16, -30, 10) * turn(0, -10, 0), 1.2 },
		{ "coral", C(42, -30, 0), 1.3 },
		{ "kelp", C(76, -36, 0) },
	}, V(8, 14, 170), V(8, 2, 0), 46)
	shot("a rock with a town", { { "reef", turn(0, 12, 0) } }, V(0, 26, 92), V(0, 6, 0), 48)
	shot("the floor, from below", {
		{ "ray", C(-26, 0, 0) * turn(-58, 180, 0) },
		{ "ray_gone", C(28, 0, 0) * turn(-58, 180, 0) },
	}, V(0, 0, 90), V(0, 0, 0), 46)
	shot("star, ring, glow, nest, bubbles", {
		{ "star", C(-9, 4, 2) * turn(0, 14, 0), 1.4 },
		{ "ring", C(9, 4, 0) * turn(0, -10, 0) },
		{ "glow", C(8, -7, 0) * turn(0, -10, 0), 0.9 },
		{ "nest", C(-8, -6, 2) * turn(14, 20, 0) },
		{ "cell", C(0, 6, -4) },
	}, V(0, 0, 30), V(0, 0, 0), 50)
end
