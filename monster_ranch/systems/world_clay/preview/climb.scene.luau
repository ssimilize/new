-- The climb through the floor of Clay Canyon, its three moments. python tools/shot.py world_clay/climb --strip 4 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local FORCE = 1 -- which of the two moments in each act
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
	s.c:require(s.c.systems:FindFirstChild("WorldClay").Moments).Force = FORCE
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
	local first, gate = way:Crossing(PLACE) or 0.5, way:Crossing(PLACE + 1) :: number
	-- Where the three moments are met.
	local met = {}
	for index, share in { 0.32, 0.58, 0.84 } do
		local low, high = first, gate
		for _ = 1, 20 do
			local middle = (low + high) / 2
			if way:UpZ(middle) < PLACE - 1 + share then
				low = middle
			else
				high = middle
			end
		end
		met[index] = high
	end
	local shots = {
		first - 1.4,
		first - 0.5,
		first - 0.12,
		first + 0.3,
		met[1] - 1.6,
		met[1] - 0.6,
		met[1] - 0.08,
		met[2] - 1.9,
		met[2] - 0.7,
		met[3] - 1.4,
		met[3] - 0.5,
		gate - 0.2,
	}
	table.sort(shots)
	local t, frame = shots[1] - 1.5, 1 / 30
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
