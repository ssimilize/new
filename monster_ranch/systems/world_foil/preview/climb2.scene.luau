-- The climb through Foil Fair, with the second of its two moments in each place. python tools/shot.py world_foil/climb2 --strip 3 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local PLACE, FORCE = 5, 2

local function start(s, slot: number)
	local out
	s:Play({
		systems = { "pets", "worlds" },
		clients = { "worlds", "world_plush", "world_foil", "world_painted" },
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
	local way = Sky.way({ from = from, to = to, top = PLACE + 1.6 })
	Worlds:Begin(way, { opens = false })
	local enter, gate = way:Crossing(PLACE) :: number, way:Crossing(PLACE + 1) :: number
	local t, frame = 0, 1 / 30
	-- Everything below goes by unseen, then the world gets the time it has in the game to be built.
	while t < enter - 1.4 do
		t = math.min(t + 0.1, enter - 1.4)
		Worlds:Climb(t)
		s:Step(1 / 60, 1 / 60)
	end
	follow(s, way:Up(t), false, 80)
	for _ = 1, 100 do
		Worlds:Climb(t)
		s:Step(1 / 60, 1 / 60)
	end
	local span = gate - enter
	local shots = { enter - 0.7, enter + 0.1 }
	for _, share in { 0.12, 0.17, 0.22, 0.32, 0.41, 0.46, 0.5, 0.6, 0.7, 0.75, 0.79, 0.9 } do
		table.insert(shots, enter + share * span)
	end
	table.insert(shots, gate + 0.12)
	table.sort(shots)
	for _, stop in shots do
		while t < stop do
			t = math.min(t + frame, stop)
			Worlds:Climb(t)
			follow(s, way:Up(t), false, 80)
			s:Step(frame, frame)
		end
		picture(s, way:Up(t), string.format("%.2f of the world", (t - enter) / span))
	end
end
