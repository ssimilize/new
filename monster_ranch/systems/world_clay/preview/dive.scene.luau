-- The dive home through Clay Canyon. python tools/shot.py world_clay/dive --strip 3 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local PLACE = 3

local function start(s, slot: number)
	local out
	s:Play(
		{
			systems = { "pets", "worlds" },
			clients = { "worlds", "world_toon", "world_jelly", "world_clay", "world_plush" },
		},
		function(c)
			out = c
		end
	)
	local Kit = s.Core.World.Kit
	for _, world in { "clay", "jelly", "plush", "toon" } do -- also what one sees above and below it, or it stands there plain
		Kit:Ready(Kit:Names(world), 100)
	end
	s:PaintedSky()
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
end

return function(s)
	local Worlds, plot = start(s, 1)
	local Sky = s.Content.Sky
	local from, to = (plot * CFrame.new(20, 6, -34)).Position, (plot * CFrame.new(38, 1, 2)).Position
	local way = Sky.way({ from = from, to = to, top = PLACE + 0.6 })
	Worlds:Begin(way, { opens = false })
	for t = 0, way.Climb, 1 / 15 do
		Worlds:Climb(t)
		follow(s, way:Up(t), false, 80)
		s:Step(1 / 15, 1 / 15)
	end
	way:Rocket(PLACE + 0.55)
	Worlds:Turn(way, PLACE + 1)
	local gate, out = way:Falling(PLACE + 1) :: number, way:Falling(PLACE) :: number
	local t, frame = gate - 1.6, 1 / 30
	local shots = { gate - 0.8, gate - 0.1, gate + 0.2 }
	for index = 1, 5 do
		table.insert(shots, gate + 0.2 + (out - gate - 0.4) * index / 5)
	end
	table.insert(shots, out + 0.3)
	for _, stop in shots do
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
