-- Plush Hills from its foot and from above. python tools/shot.py world_plush/foot --strip 2 --size 852x480
return function(s)
	local out
	s:Play(
		{ systems = { "pets", "worlds" }, clients = { "worlds", "world_clay", "world_plush", "world_foil" } },
		function(c)
			out = c
		end
	)
	for _, world in { "plush", "clay", "foil" } do
		s.Core.World.Kit:Ready(s.Core.World.Kit:Names(world), 100)
	end
	s:PaintedSky()
	s:Step(1)
	local Worlds, Sky = out.kernel:Get("Worlds"), s.Content.Sky
	local plot = Sky.plot(1)
	local way = Sky.way({
		from = (plot * CFrame.new(20, 6, -34)).Position,
		to = (plot * CFrame.new(38, 1, 2)).Position,
		top = 4.8,
	})
	Worlds:Begin(way, { opens = false })
	local gate, out3 = way:Crossing(4) :: number, way:Crossing(4 + 0.8) :: number
	local t = 0
	local function fly(till: number)
		while t < till do
			t = math.min(t + 1 / 15, till)
			Worlds:Climb(t)
			s:Camera(way:Up(t) * CFrame.new(0, -3, 22), 80)
			s:Step(1 / 15, 1 / 15)
		end
	end
	-- From beside the flyer: where, looking where. x is towards the tower of the world, y up, z along the way.
	local function look(label: string, eye: Vector3, at: Vector3, fov: number)
		local here = way:Up(t)
		local axis = Vector3.new(-here.Position.X, 0, -here.Position.Z).Unit
		local frame = CFrame.fromMatrix(here.Position, axis, Vector3.yAxis)
		s:Camera(CFrame.lookAt(frame * eye, frame * at), fov)
		s:Step(0.7, 1 / 20)
		local flyer = s:Avatar(here * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(label)
		flyer:Destroy()
	end
	fly(gate + 0.14 * (out3 - gate))
	look("from its foot", Vector3.new(-20, 0, 0), Vector3.new(200, 190, 0), 80)
	fly(gate + 0.5 * (out3 - gate))
	look("down on it all", Vector3.new(0, 60, 0), Vector3.new(170, -230, 0), 80)
end
