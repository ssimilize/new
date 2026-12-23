-- The dive home through the ceiling and the Moon. python tools/shot.py world_moon/dive --strip 4 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local function start(s, slot: number)
	local out
	s:Play(
		{ systems = { "pets", "worlds" }, clients = { "worlds", "world_moon", "world_toon", "world_fluff" } },
		function(c)
			out = c
		end
	)
	local Kit = s.Core.World.Kit
	local names = Kit:Names("moon")
	for _, id in { "fluff", "toon" } do
		table.move(Kit:Names(id), 1, #Kit:Names(id), #names + 1, names)
	end
	Kit:Ready(names, 100)
	s:Step(1)
	return out.kernel:Get("Worlds"), s.Content.Sky.plot(slot)
end
-- Behind the flyer and a little below, never steeper than 52 degrees up; on the dive above it, never steeper than 68 down.
local function follow(s, at: CFrame, down: boolean, fov: number)
	local look = at.LookVector
	local flat = Vector3.new(look.X, 0, look.Z).Unit
	local pitch = math.clamp(math.asin(look.Y), -math.rad(68), math.rad(52))
	local aim = flat * math.cos(pitch) + Vector3.yAxis * math.sin(pitch)
	local camera = CFrame.lookAt(at.Position - aim * 22, at.Position)
	s:Camera(camera * CFrame.new(0, if down then 3 else -3, 0), fov)
	return camera
end

return function(s)
	s:PaintedSky()
	local Worlds, plot = start(s, 1)
	-- A calm clock: the Stack builds by real time, and this computer is not the player's.
	local calm = os.clock
	s.Core.World.Stack._clock = function()
		return calm() / 3
	end
	local Sky = s.Content.Sky
	local from, to = (plot * CFrame.new(20, 6, -34)).Position, (plot * CFrame.new(38, 1, 2)).Position
	local way = Sky.way({ from = from, to = to, top = 9.35 })
	Worlds:Begin(way, { opens = false })
	for t = 0, way.Climb, 1 / 10 do
		Worlds:Climb(t)
		s:Step(1 / 10, 1 / 10)
	end
	way:Rocket(9.4)
	Worlds:Turn(way, 10)
	local gate = way:Falling(10) :: number
	local t, frame = 0, 1 / 30
	for _, stop in
		{
			gate - 1.5,
			gate - 0.6,
			gate - 0.1,
			gate + 0.2,
			gate + 0.8,
			gate + 1.6,
			gate + 2.4,
			gate + 2.8,
			gate + 3.1,
			gate + 3.5,
		}
	do
		while t < stop do
			t = math.min(t + frame, stop)
			Worlds:Fall(t)
			follow(s, way:Down(t), true, 84)
			s:Step(frame, frame)
		end
		local flyer = s:Avatar(way:Down(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%.1f s, z %.2f", t, way:DownZ(t)))
		flyer:Destroy()
	end
	Worlds:Home()
end
