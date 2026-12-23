-- The climb through Toon Meadows and its ceiling. python tools/shot.py world_toon/climb --strip 4 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local function start(s, slot: number)
	local out
	s:Play({ systems = { "pets", "worlds" }, clients = { "worlds", "world_toon" } }, function(c)
		out = c
	end)
	local Kit = s.Core.World.Kit
	local names = Kit:Names("toon")
	for _, id in { "jelly", "clay" } do
		table.move(Kit:Names(id), 1, #Kit:Names(id), #names + 1, names)
	end
	Kit:Ready(names, 100)
	s:Step(3)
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
	local Worlds, plot = start(s, 1)
	local Sky = s.Content.Sky
	local from, to = (plot * CFrame.new(20, 6, -34)).Position, (plot * CFrame.new(38, 1, 2)).Position
	local way = Sky.way({ from = from, to = to, top = 1.6 })
	Worlds:Begin(way, { opens = false })
	local gate = way:Crossing(2) :: number
	local shots = { 0.5, 0.9, 1.5, 1.9, 2.2, 2.7, 3.1, 3.5, 3.8, 4.2, gate - 0.2, gate + 0.15 }
	table.sort(shots)
	local flyer: any
	local t, frame = 0, 1 / 30
	for _, stop in shots do
		while t < stop do
			t = math.min(t + frame, stop)
			local at = way:Up(t)
			Worlds:Climb(t)
			follow(s, at, false, 80)

			s:Step(frame, frame)
		end
		flyer = s:Avatar(way:Up(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%.1f s, z %.2f", t, way:UpZ(t)))
		flyer:Destroy()
	end
end
