-- Jelly Lagoon from its foot, its tower, its islands and the three moments from the side. python tools/shot.py world_jelly/foot --strip 4
return function(s)
	local out
	s:Play(
		{ systems = { "pets", "worlds" }, clients = { "worlds", "world_toon", "world_jelly" } },
		function(c)
			out = c
		end
	)
	local Kit = s.Core.World.Kit
	local names = Kit:Names("jelly")
	for _, id in { "toon", "clay" } do
		table.move(Kit:Names(id), 1, #Kit:Names(id), #names + 1, names)
	end
	Kit:Ready(names, 100)
	s:Step(1)
	local Worlds, Sky = out.kernel:Get("Worlds"), s.Content.Sky
	local plot = Sky.plot(1)
	local way = Sky.way({
		from = (plot * CFrame.new(20, 6, -34)).Position,
		to = (plot * CFrame.new(38, 1, 2)).Position,
		top = 2.8,
	})
	s:PaintedSky()
	Worlds:Begin(way, { opens = false })
	local t = 0
	local function fly(till: number)
		while t < till do
			t = math.min(t + 1 / 20, till)
			Worlds:Climb(t)
			s:Camera(way:Up(t) * CFrame.new(0, -3, 22), 80)
			s:Step(1 / 20, 1 / 20)
		end
	end
	local gate, out3 = way:Crossing(2) :: number, way:Crossing(3) :: number
	local long = out3 - gate
	-- From beside the flyer: where, looking where (both from the flyer, y up).
	local function look(label: string, eye: Vector3, at: Vector3, fov: number)
		local here = way:Up(t)
		local flat = CFrame.lookAt(here.Position, here.Position + here.LookVector * Vector3.new(1, 0, 1))
		s:Camera(CFrame.lookAt(flat * eye, flat * at), fov)
		s:Step(0.7, 1 / 20)
		local flyer = s:Avatar(here * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(label)
		flyer:Destroy()
	end
	fly(gate + 0.12 * long)
	look("bears from outside", Vector3.new(150, -10, 60), Vector3.new(0, 10, 0), 60)
	look("the tower from the way", Vector3.new(0, 0, 0), Vector3.new(-240, 60, -40), 80)
	look("up along the tower", Vector3.new(-120, -20, 0), Vector3.new(-230, 160, -30), 80)
	fly(gate + 0.22 * long)
	look("whale from outside", Vector3.new(260, 30, 40), Vector3.new(0, 40, -40), 60)
	fly(gate + 0.45 * long)
	look("far ring", Vector3.new(90, 0, 0), Vector3.new(300, 20, -200), 80)
	look("near islands", Vector3.new(-60, 20, 0), Vector3.new(-160, 0, -90), 70)
	fly(gate + 0.78 * long)
	look("pudding and spoon", Vector3.new(60, -20, 70), Vector3.new(-50, 60, -60), 80)
	look("down on it all", Vector3.new(0, 60, 60), Vector3.new(-150, -260, -60), 80)
end
