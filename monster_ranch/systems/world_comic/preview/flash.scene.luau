-- Comic City in one flight up, a picture every 1/15 of a second, small: what python tools/flashes.py counts.
-- python tools/shot.py world_comic/flash --strip 0 --size 256x144 --scale 1 --out <folder>, then python tools/flashes.py <folder> 15
local ID, PLACE, TOP = "comic", 3, 4.6

return function(s)
	local out, h, player = s:Play({
		systems = { "pets", "worlds" },
		clients = { "worlds", "world_toon", "world_clay", "world_plush", "world_" .. ID },
	}, function() end)
	local Dreams = out:require(s.game:GetService("ReplicatedStorage").Content.Dreams)
	-- Only this one, whatever day it is.
	for _, row in Dreams.All do
		if row.id == ID then
			Dreams.List, Dreams.FLOORS = { row }, { PLACE }
		end
	end
	local Kit, Stack = s.Core.World.Kit, s.Core.World.Stack
	h:Section(player, "Worlds").open = 9
	h.kernel.State:Dirty(player, { "profile", "Worlds", "open" })
	h.kernel.State:FlushAll()
	Stack:Wear(0, 9)
	s.Core.Stage.World(ID, 0)
	s:Step(0.1)
	Kit:Ready(Kit:Names(ID), 100)
	s:Step(3)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local Worlds, Sky = out.kernel:Get("Worlds"), s.Content.Sky
	local plot = Sky.plot(1)
	local way = Sky.way({
		from = (plot * CFrame.new(20, 6, -34)).Position,
		to = (plot * CFrame.new(38, 1, 2)).Position,
		top = TOP,
	})
	Worlds:Begin(way, { opens = false })
	local from, gate = way:Crossing(PLACE), way:Crossing(PLACE + 1)
	local t, frame = from - 0.5, 1 / 30
	Worlds:Climb(t)
	local index = 0
	while t < gate + 0.3 do
		t += frame
		index += 1
		Worlds:Climb(t)
		local at = way:Up(t)
		local look = at.LookVector
		local pitch = math.clamp(math.asin(look.Y), -math.rad(68), math.rad(52))
		local aim = Vector3.new(look.X, 0, look.Z).Unit * math.cos(pitch) + Vector3.yAxis * math.sin(pitch)
		s:Camera(CFrame.lookAt(at.Position - aim * 22, at.Position) * CFrame.new(0, -3, 0), 80)
		s:Step(frame, frame)
		if index % 2 == 0 then
			s:Shot(string.format("%.2f s", t))
		end
	end
end
