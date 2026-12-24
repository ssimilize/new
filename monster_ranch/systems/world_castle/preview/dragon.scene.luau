-- The dragon, put together as in the game. python tools/shot.py world_castle/dragon --strip 2 --size 1136x640
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_castle" } }, function() end)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("castle", 0)
	Kit:Ready(Kit:Names("castle"), 100)
	s:Step(1)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local Dragon =
		out:require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldCastle.Dragon)
	local place = {
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return CFrame.new(0, 300, 0)
		end,
	}
	local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
	local dragon = Dragon.New(place, 3.5)
	local function shot(
		label: string,
		body: CFrame,
		head: CFrame,
		beat: number,
		options: any,
		eye: Vector3,
		look: Vector3,
		fov: number
	)
		Dragon.Pose(dragon, C(0, 300, 0) * body, C(0, 300, 0) * head, beat, options)
		s:Camera(CFrame.lookAt(eye + V(0, 300, 0), look + V(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
	end
	-- Upright in the air, his chest to us.
	local body, head = A(-1.1, 0, 0), C(-6, 74, 60) * A(0.3, -0.1, 0)
	shot("roar", body, head, 0.3, { open = 1, angry = 1, flap = 1 }, V(0, 10, 230), V(0, 26, 0), 72)
	shot("face", body, head, 0.3, { open = 0.15, angry = 0 }, V(-20, 70, 170), V(-6, 84, 60), 40)
	shot("roar, near", body, head, 0.3, { open = 1, angry = 1 }, V(40, 50, 160), V(-6, 80, 60), 45)
	shot(
		"side",
		A(-0.15, math.pi / 2, 0),
		C(100, 44, 0) * A(0, math.pi / 2, 0),
		0.05,
		{ flap = 1 },
		V(0, 40, 260),
		V(-20, 10, 0),
		70
	)
	shot(
		"from above, behind",
		A(0.3, math.pi, 0),
		C(0, 20, -95) * A(0.2, math.pi, 0),
		0.1,
		{ flap = 1 },
		V(0, 110, 200),
		V(0, 0, -30),
		70
	)
	shot(
		"sitting",
		C(0, 30, 0) * A(-1, 0, 0),
		C(0, 100, 34),
		0,
		{ fold = 1, coil = { cframe = C(0, 300, 0), radius = 40, drop = 56, from = -1.57, share = 0 } },
		V(60, 60, 240),
		V(0, 50, 0),
		60
	)
end
