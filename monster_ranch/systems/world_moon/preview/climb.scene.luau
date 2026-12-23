-- The climb through the Moon, from the last second of Fluff Peaks. python tools/shot.py world_moon/climb --strip 4 --size 1136x640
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
	s:PaintedSky()
	local Worlds, plot = start(s, 1)
	-- A calm clock: the Stack builds by real time, and this computer is not the player's.
	local calm = os.clock
	s.Core.World.Stack._clock = function()
		return calm() / 3
	end
	local Sky = s.Content.Sky
	local from, to = (plot * CFrame.new(20, 6, -34)).Position, (plot * CFrame.new(38, 1, 2)).Position
	local way = Sky.way({ from = from, to = to, top = 9.4 })
	Worlds:Begin(way, { opens = false })
	local gate = way:Crossing(9) :: number
	local shots = { gate - 1.4, gate - 0.2 }
	for _, z in { 8.08, 8.12, 8.16, 8.3, 8.4, 8.47, 8.6, 8.76, 8.83, 8.88 } do
		local low, high = gate, way.Climb
		for _ = 1, 20 do -- when is that?
			local mid = (low + high) / 2
			if way:UpZ(mid) < z then
				low = mid
			else
				high = mid
			end
		end
		table.insert(shots, low)
	end
	table.sort(shots)
	local t, frame = 0, 1 / 30
	while t < gate - 6 do -- the worlds below, in a hurry; from here on the Stack needs its frames
		t += 1 / 8
		Worlds:Climb(t)
		s:Step(1 / 8, 1 / 8)
	end
	for _, stop in shots do
		while t < stop do
			t = math.min(t + frame, stop)
			Worlds:Climb(t)
			follow(s, way:Up(t), false, 80)
			s:Step(frame, frame)
		end
		local flyer = s:Avatar(way:Up(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%.1f s, z %.2f", t, way:UpZ(t)))
		flyer:Destroy()
	end
end
