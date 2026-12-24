-- The kitten, put together as in the game. python tools/shot.py world_toys/kitten --strip 2 --size 1136x640
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_toys" } }, function() end)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("toys", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local Kitten =
		out:require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldToys.Kitten)
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	Kit:Ready(Kit:Names("toys"), 60)
	local foot = C(0, 300, 0)
	local kitten = Kitten.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return foot
		end,
	}, 1)
	local function shot(
		label: string,
		head: CFrame,
		options: any,
		eye: Vector3,
		look: Vector3,
		fov: number,
		yaw: number?
	)
		Kitten.Pose(kitten, foot * turn(0, yaw or 0, 0), foot * head, options)
		s:Camera(CFrame.lookAt(eye + foot.Position, look + foot.Position), fov)
		s:Step(0.2)
		s:Shot(label)
	end
	shot("asleep", C(0, 50, 8) * turn(18, 0, 8), { look = "shut" }, V(30, 60, 130), V(0, 38, 0), 45)
	shot("awake", C(0, 58, 7) * turn(-4, 14, 0), { look = "slit" }, V(30, 60, 130), V(0, 40, 0), 45)
	shot("her face", C(0, 58, 7), { look = "big" }, V(0, 58, 74), V(0, 56, 0), 45)
	shot("meow", C(0, 58, 7), { look = "big", meow = true }, V(34, 62, 66), V(0, 57, 0), 45)
	shot(
		"looong",
		C(54, 128, 60) * turn(0, 20, -8),
		{ look = "big", right = C(110, 118, 80) * turn(-70, 10, 0) },
		V(110, 90, 230),
		V(40, 76, 0),
		50
	)
	shot("from behind", C(0, 58, 7), { look = "slit" }, V(-60, 70, -120), V(0, 38, 0), 45)
	shot(
		"beans",
		C(-10, 62, 7) * turn(0, 12, 0),
		{ look = "big", right = foot * C(26, 58, 56) * turn(-86, 0, 0) },
		V(8, 62, 120),
		V(4, 56, 0),
		38
	)
end
