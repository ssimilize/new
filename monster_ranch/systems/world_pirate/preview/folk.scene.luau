-- The kraken, his crew and their islands, near. python tools/shot.py world_pirate/folk --strip 3 --size 800x450
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_pirate" } }, function() end)
	local Pirate = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldPirate
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("pirate", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	Kit:Ready(Kit:Names("pirate"), 60)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local made = {}
		for index, row in list do
			made[index] =
				Kit:Put("pirate/" .. row[1], C(0, 900, 0) * row[2], { scale = row[3] or 1, shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 900, 0), look + V(0, 900, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local Kraken = out:require(Pirate.Kraken)
	local kraken = Kraken.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return C(0, 900, 0)
		end,
	}, 1)
	local home = C(0, 900, 0)
	local function pose(cframe: CFrame, look: string, mouth: string, reach: number)
		Kraken.Pose(kraken, cframe, { look = look, mouth = mouth, arms = Kraken.Arms(cframe, 1, 0.6, reach) })
	end
	local ship = { "ship", C(0, 0, 44) * turn(0, 90, 0), 0.92 }
	pose(home * turn(0, 12, 0), "sleepy", "smile", 0)
	shot(
		"half asleep, his ship in his arms",
		{ { "ship", turn(0, 12, 0) * ship[2], 0.92 } },
		V(0, 40, 250),
		V(0, 14, 0),
		48
	)
	pose(home * turn(0, -14, 0), "big", "smile", 0.5)
	shot("he has seen somebody", {}, V(0, 34, 170), V(0, 34, 0), 44)
	pose(home * turn(6, 10, -4), "happy", "open", 1)
	shot("happy", {}, V(0, 40, 220), V(0, 26, 0), 46)
	Kraken.Pose(kraken, C(0, -4000, 0), { look = "big", arms = Kraken.Arms(C(0, -4000, 0), 1, 0, 0) })
	shot("ship, from the side and from below", {
		{ "ship", C(-52, -14, 0) * turn(0, 62, 0) },
		{ "ship", C(66, 0, -20) * turn(-24, -40, 0) },
	}, V(0, 12, 190), V(0, 12, 0), 48)
	shot("sailor, captain, bather, shark", {
		{ "sailor", C(-24, 0, 0) * turn(0, 14, 0) },
		{ "captain", C(-7, 0, 2) * turn(0, 6, 0) },
		{ "bather", C(10, 0, 0) * turn(0, -8, 0) },
		{ "shark", C(27, 0, 0) * turn(0, -14, 0) },
	}, V(2, 12, 54), V(2, 8, 0), 44)
	shot("island, mountain, lighthouse", {
		{ "island", C(-66, -8, 0) * turn(0, 16, 0) },
		{ "mountain", C(26, -30, -40) },
		{ "lighthouse", C(76, -20, 20) * turn(0, -14, 0) },
	}, V(0, 26, 190), V(4, 0, 0), 50)
	shot("gold of the floor, from below", {
		{ "coin", C(-24, 0, 0) * turn(-58, 0, 0) },
		{ "coin_open", C(26, 0, 0) * turn(-58, 0, 0) },
		{ "bather", C(0, 24, -20), 1.4 },
	}, V(0, 0, 80), V(0, 4, 0), 50)
	shot("waterspout, cloud, boat", {
		{ "spout", C(-60, 0, -60) * turn(30, 0, 10) },
		{ "cloud", C(52, 34, 0) },
		{ "boat", C(50, -20, 20) * turn(0, 60, 0), 1.6 },
	}, V(0, 10, 170), V(0, 0, 0), 50)
	shot("chest, pillow, items", {
		{ "chest", C(-12, 1, 0) * turn(0, 14, 0), 0.6 },
		{ "pillow", C(1, 7, 0) * turn(0, 8, 8), 0.6 },
		{ "feather", C(7, 9, 0) * turn(0, 0, 40), 0.6 },
		{ "star", C(-11, -7, 2) * turn(0, 14, 0), 1.4 },
		{ "ring", C(12, 3, 0) * turn(0, -10, 0) },
		{ "glow", C(12, -8, 0) * turn(0, -10, 0), 0.8 },
		{ "puffer", C(-3, -7, 0) * turn(0, 10, 0) },
		{ "nest", C(4, -9, 2), 0.8 },
	}, V(0, 0, 32), V(0, 0, 0), 50)
end
