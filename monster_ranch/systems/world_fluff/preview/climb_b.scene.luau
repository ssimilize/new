-- Through Fluff Peaks: the other three moments. python tools/shot.py world_fluff/climb_b --strip 3 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local ID, PLACE, TOP = "fluff", 8, 9.4

return function(s)
	local out
	s:Play(
		{ systems = { "pets", "worlds" }, clients = { "worlds", "world_film", "world_" .. ID } },
		function(c)
			out = c
		end
	)
	local Kit, Stack = s.Core.World.Kit, s.Core.World.Stack
	s.Core.Stage.World(ID, 0)
	Kit:Ready(Kit:Names(ID), 100)
	s:Step(3)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local Worlds, Sky = out.kernel:Get("Worlds"), s.Content.Sky
	local plot = Sky.plot(1)
	local way = Sky.way({
		from = (plot * CFrame.new(20, 6, -34)).Position,
		to = (plot * CFrame.new(38, 1, 2)).Position,
		top = TOP,
	})
	-- Every flight draws its own three; here always the same.
	out:require(out.systems:FindFirstChild("WorldFluff").Moments).Force = 1
	Worlds:Begin(way, { opens = false })
	local from, gate = way:Crossing(PLACE), way:Crossing(PLACE + 1)
	local t, frame = from - 1.6, 1 / 30
	local function go(stop: number, label: string)
		while t < stop do
			t = math.min(t + frame, stop)
			Worlds:Climb(t)
			local at = way:Up(t)
			-- Behind the flyer and a little below, never steeper than 52 degrees up.
			local look = at.LookVector
			local pitch = math.clamp(math.asin(look.Y), -math.rad(68), math.rad(52))
			local aim = Vector3.new(look.X, 0, look.Z).Unit * math.cos(pitch)
				+ Vector3.yAxis * math.sin(pitch)
			s:Camera(CFrame.lookAt(at.Position - aim * 22, at.Position) * CFrame.new(0, -3, 0), 80)
			s:Step(frame, frame)
		end
		local flyer = s:Avatar(way:Up(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%s: %.1f s, z %.2f", label, t, way:UpZ(t)))
		flyer:Destroy()
	end
	go(from - 0.5, "the ceiling below")
	go(from + 0.2, "from its foot")
	local row = Stack._rows[PLACE]
	for _, one in table.clone(row.moments or {}) do
		local at = one.at
		local name = if at.data.play then at.data.play.name else one.moment.name
		go(at.t - 0.7, name)
		go(at.t - 0.2, name)
		if name == "sneeze" then
			go(at.t + 0.08, "choo")
		end
	end
	go(gate - 0.35, "the ceiling")
	print(string.format("%.1f s in this world, parts %d", gate - from, (Stack:Count())))
end
