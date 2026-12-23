-- Home through Fluff Peaks: the skyline from above, then its floor. python tools/shot.py world_fluff/dive --strip 3 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local ID, PLACE = "fluff", 8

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
		top = PLACE + 0.9,
	})
	-- Straight to the top: the climb has its own scene.
	Worlds:Begin(way, { opens = false })
	for t = way.Climb - 1, way.Climb, 1 / 10 do
		Worlds:Climb(t)
		s:Camera(way:Up(t), 80)
		s:Step(1 / 10, 1 / 10)
	end
	way:Rocket(PLACE + 0.95)
	Worlds:Turn(way, 2)
	local gate = way:Falling(PLACE) :: number
	local t, frame = 0, 1 / 30
	for _, stop in { gate * 0.15, gate * 0.4, gate * 0.65, gate * 0.85, gate - 0.1, gate + 0.35 } do
		while t < stop do
			t = math.min(t + frame, stop)
			Worlds:Fall(t)
			local at = way:Down(t)
			local look = at.LookVector
			local pitch = math.clamp(math.asin(look.Y), -math.rad(68), math.rad(52))
			local aim = Vector3.new(look.X, 0, look.Z).Unit * math.cos(pitch)
				+ Vector3.yAxis * math.sin(pitch)
			s:Camera(CFrame.lookAt(at.Position - aim * 22, at.Position) * CFrame.new(0, 3, 0), 84)
			s:Step(frame, frame)
		end
		local flyer = s:Avatar(way:Down(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%.1f s, z %.2f", t, way:DownZ(t)))
		flyer:Destroy()
	end
	print("parts", (Stack:Count()))
end
