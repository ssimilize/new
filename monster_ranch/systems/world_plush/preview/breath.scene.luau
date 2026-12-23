-- The floor of Plush Hills in the very second in which the picture stands still there, through the flight's own camera, for
-- somebody who has never been here. python tools/shot.py world_plush/breath --strip 3 --size 852x480
local PLACE = 4

return function(s)
	local out
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "worlds", "world_plush", "flight" } },
		function(c)
			out = c
		end
	)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("plush"), 100)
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
	Worlds:Begin(way, { opens = false })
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
	local t = 0
	for _, stop in { gate - 1.1, gate - 0.6, gate - 0.35, gate - 0.15, gate - 0.01, gate + 0.25 } do
		while t < stop do
			local frame = math.min(if t < gate - 2.5 then 1 / 10 else 1 / 30, stop - t + 1e-6)
			t += frame
			local beside = t - gate
			local hole =
				math.max(0, 1 - (if beside < 0 then -beside / 0.55 else math.max(0, beside - 0.12) / 0.35))
			view.Frame, view.Hole = way:Up(t), hole * hole * (3 - 2 * hole)
			Worlds:Climb(t)
			local cframe, fov = film(frame)
			s:Camera(cframe, fov)
			s:Step(frame, frame)
		end
		local flyer = s:Avatar(way:Up(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%.2f s to the floor", gate - t))
		flyer:Destroy()
	end
end
