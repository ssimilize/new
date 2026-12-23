-- The dive through Foil Fair. python tools/shot.py world_foil/dive --strip 3 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local PLACE, FORCE = 5, 1

local function start(s, slot: number)
	local out
	s:Play({
		systems = { "pets", "worlds" },
		clients = { "worlds", "world_toon", "world_plush", "world_foil", "world_painted" },
	}, function(c)
		out = c
	end)
	local Kit = s.Core.World.Kit
	for _, world in { "foil", "plush", "painted" } do -- also what one sees below and above it, or it stands there plain
		Kit:Ready(Kit:Names(world), 100)
	end
	s.c:require(s.c.systems:FindFirstChild("WorldFoil").Moments).Force = FORCE
	if s.PaintedSky then
		s:PaintedSky()
	end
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
local function picture(s, at: CFrame, label: string)
	local flyer = s:Avatar(at * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
	s:Shot(label)
	flyer:Destroy()
end

return function(s)
	local Worlds, plot = start(s, 3)
	local Sky = s.Content.Sky
	local from, to = (plot * CFrame.new(20, 6, -34)).Position, (plot * CFrame.new(38, 1, 2)).Position
	local way = Sky.way({ from = from, to = to, top = PLACE + 1.5 })
	Worlds:Begin(way, { opens = false })
	for t = 0, way.Climb, 1 / 10 do
		Worlds:Climb(t)
		s:Step(1 / 60, 1 / 60)
	end
	way:Rocket(PLACE + 1.55)
	Worlds:Turn(way, 2)
	local gate, out = way:Falling(PLACE + 1) :: number, way:Falling(PLACE) :: number
	local t, frame = 0, 1 / 30
	follow(s, way:Down(0), true, 84)
	for _ = 1, 100 do
		Worlds:Fall(0)
		s:Step(1 / 60, 1 / 60)
	end
	local span = out - gate
	for _, share in { -0.5, -0.2, 0.05, 0.2, 0.35, 0.5, 0.65, 0.8, 0.93 } do
		local stop = gate + share * span
		while t < stop do
			t = math.min(t + frame, stop)
			Worlds:Fall(t)
			follow(s, way:Down(t), true, 84)
			s:Step(frame, frame)
		end
		picture(s, way:Down(t), string.format("%.2f of the fall", share))
	end
	Worlds:Home()
end
