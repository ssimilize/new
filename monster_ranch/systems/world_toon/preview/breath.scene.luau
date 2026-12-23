-- A floor of clouds (over Toon Meadows when Jelly Lagoon is not there, and in the Deep Sky): the second in which the picture holds its breath, through the flight's own camera.
-- python tools/shot.py world_toon/breath --strip 3 --size 1136x640
local PLACE = 2

return function(s)
	local out
	s:Play({
		systems = { "pets", "worlds", "eggs", "flight" },
		clients = { "worlds", "world_toon", "flight" },
	}, function(c)
		out = c
	end)
	for _, id in { "toon" } do
		s.Core.World.Kit:Ready(s.Core.World.Kit:Names(id), 100)
	end
	s:PaintedSky()
	s:Step(1)
	local Worlds, Sky = out.kernel:Get("Worlds"), s.Content.Sky
	local Film = out:require(out.systems:FindFirstChild("Flight").Film)
	local plot = Sky.plot(1)
	local way = Sky.way({
		from = (plot * CFrame.new(20, 6, -34)).Position,
		to = (plot * CFrame.new(38, 1, 2)).Position,
		top = PLACE + 0.6,
	})
	Worlds:Begin(way)
	local gate = way:Crossing(PLACE) :: number
	local view = {
		Frame = way:Up(0),
		X = 0,
		Y = 0,
		VX = 0,
		Speed = 0.6,
		Roll = 0,
		Over = 0,
		Turn = 0,
		Lift = 0,
		Tide = 0,
	}
	view.Hole, view.Near, view.Ground, view.Aside = 0, 0, 0, 1
	local film = Film.climb(view, false)
	local t, held, clock = 0, 0, 0
	-- Seconds from the moment the flyer is at the floor; the course stands still for as long as Climb says.
	for _, stop in { -0.6, -0.2, 0.05, 0.3, 0.6, 0.95, 1.1, 1.35, 1.8 } do
		while clock < stop + gate do
			local frame = math.min(if clock < gate - 2.5 then 1 / 10 else 1 / 30, stop + gate - clock + 1e-6)
			clock += frame
			if held > 0 then
				held -= frame
			else
				t += frame
			end
			local beside = t - gate
			local hole =
				math.max(0, 1 - (if beside < 0 then -beside / 0.55 else math.max(0, beside - 0.12) / 0.35))
			view.Frame, view.Hole = way:Up(t), hole * hole * (3 - 2 * hole)
			held = math.max(held, Worlds:Climb(t) or 0)
			local cframe, fov = film(frame)
			s:Camera(cframe, fov)
			s:Step(frame, frame)
		end
		local flyer = s:Avatar(way:Up(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%.2f s", clock - gate))
		flyer:Destroy()
	end
end
