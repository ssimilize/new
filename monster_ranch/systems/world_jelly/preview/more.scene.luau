-- The second plays of the three acts, each before, at and just past the flyer. python tools/shot.py world_jelly/more --strip 3
local PLACE, FOLDER = 2, "WorldJelly"

return function(s)
	local out
	s:Play(
		{ systems = { "pets", "worlds" }, clients = { "worlds", "world_toon", "world_jelly" } },
		function(c)
			out = c
		end
	)
	local Kit = s.Core.World.Kit
	Kit:Ready(Kit:Names("jelly"), 100)
	s:Step(1)
	local Moments = out:require(out.systems:FindFirstChild(FOLDER).Moments)
	Moments.Force = 2
	local Worlds, Sky = out.kernel:Get("Worlds"), s.Content.Sky
	local plot = Sky.plot(1)
	local way = Sky.way({
		from = (plot * CFrame.new(20, 6, -34)).Position,
		to = (plot * CFrame.new(38, 1, 2)).Position,
		top = PLACE + 0.6,
	})
	s:PaintedSky()
	Worlds:Begin(way, { opens = false })
	local t, frame = 0, 1 / 30
	-- The pool gives way before it breaks.
	local pool = {
		name = "the pool gives way",
		at = function()
			return -0.001
		end,
	}
	for _, moment in { pool, Moments.List[1], Moments.List[2], Moments.List[3] } do
		local z, when = PLACE - 1 + moment.at(way), 0
		while way:UpZ(when) < z do
			when += 0.01
		end
		for _, since in if moment == pool then { -0.5, -0.12 } else { -1, -0.7, -0.45, -0.2 } do
			while t < when + since do
				t += frame
				Worlds:Climb(t)
				-- Behind the flyer and a little below, never steeper than 52 degrees.
				local at = way:Up(t)
				local look = at.LookVector
				local flat = Vector3.new(look.X, 0, look.Z).Unit
				local pitch = math.clamp(math.asin(look.Y), 0, math.rad(52))
				local aim = flat * math.cos(pitch) + Vector3.yAxis * math.sin(pitch)
				s:Camera(CFrame.lookAt(at.Position - aim * 22, at.Position) * CFrame.new(0, -3, 0), 80)
				s:Step(frame, frame)
			end
			local flyer = s:Avatar(way:Up(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
			s:Shot(string.format("%s, %.1f s", moment.name, since))
			flyer:Destroy()
		end
	end
end
