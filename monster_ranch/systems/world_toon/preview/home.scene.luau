-- Toon Meadows from the ground: standing on a ranch, looking at the tower, up, to the side, back. python tools/shot.py world_toon/home --strip 2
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
	s:Step(1)
	return out.kernel:Get("Worlds"), s.Content.Sky.plot(slot)
end

return function(s)
	local _, plot = start(s, 1)
	s:Avatar(plot * CFrame.new(4, 0, 12))
	s:Step(1)
	local eye = plot * CFrame.new(0, 7, 30)
	local function look(label: string, pitch: number, yaw: number, fov: number)
		s:Camera(eye * CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch), 0, 0), fov)
		s:Step(2) -- things that were behind the camera need a second to move again
		s:Shot(label)
	end
	look("at the tower", 14, 0, 70)
	look("looking up", 40, -24, 75)
	look("to the side", 8, -80, 70)
	look("back", 6, 180, 70)
	s:Camera(CFrame.lookAt(Vector3.new(420, 260, 420), Vector3.new(0, 40, 0)), 60)
	s:Step(2)
	s:Shot("from above")
	s:Camera(CFrame.lookAt(Vector3.new(120, 14, 60), Vector3.new(0, 60, 0)), 75)
	s:Step(1)
	s:Shot("at its foot")
end
