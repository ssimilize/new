-- From the foot of Painted Forest. python tools/shot.py world_painted/foot --strip 2 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local PLACE, FORCE = 6, 1

local function start(s, slot: number)
	local out
	s:Play({ systems = { "pets", "worlds" }, clients = { "worlds", "world_painted" } }, function(c)
		out = c
	end)
	local Kit = s.Core.World.Kit
	Kit:Ready(Kit:Names("painted"), 100)
	s.c:require(s.c.systems:FindFirstChild("WorldPainted").Moments).Force = FORCE
	if s.PaintedSky then
		s:PaintedSky()
	end
	return out.kernel:Get("Worlds"), s.Content.Sky.plot(slot)
end
return function(s)
	local Worlds, plot = start(s, 3)
	local Sky = s.Content.Sky
	local from, to = (plot * CFrame.new(20, 6, -34)).Position, (plot * CFrame.new(38, 1, 2)).Position
	local way = Sky.way({ from = from, to = to, top = PLACE + 1.6 })
	Worlds:Begin(way, { opens = false })
	local enter = way:Crossing(PLACE) :: number
	local t = 0
	while t < enter + 0.25 do
		t += 0.1
		Worlds:Climb(t)
		s:Step(1 / 60, 1 / 60)
	end
	local at = way:Up(t).Position
	local low = s.Content.Laws.floorStuds(PLACE)
	local out = Vector3.new(at.X, 0, at.Z).Unit
	local function look(radius: number, turn: number, up: number, share: number, fov: number, label: string)
		local spot = CFrame.Angles(0, turn, 0):VectorToWorldSpace(out) * radius + Vector3.new(0, low + up, 0)
		s:Camera(CFrame.lookAt(spot, Vector3.new(0, low + share * 600, 0)), fov)
		s:Step(2.5, 1 / 30)
		s:Shot(label)
	end
	look(262, 0, 24, 0.36, 80, "at the foot, where one comes in")
	look(262, 2.1, 24, 0.36, 80, "a third around")
	look(262, 4.2, 30, 0.3, 80, "two thirds around")
	look(262, 1, 300, 0.45, 80, "half-way, level")
	look(262, 3.4, 480, 0.4, 80, "high, down a little")
	look(250, 5.2, 330, 0.9, 80, "up to the roof")
	-- A blot was hit: the colour goes, and comes back.
	s.c:require(s.c.systems:FindFirstChild("WorldPainted").Place).Bump()
	s:Step(0.2, 1 / 30)
	s:Shot("ink, a fifth of a second later")
	s:Step(1.6, 1 / 30)
	s:Shot("and it seeps back")
end
