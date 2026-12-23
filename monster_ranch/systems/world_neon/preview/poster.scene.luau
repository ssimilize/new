-- The poster of Neon Stage: the singer in the middle, her city behind her. And two looks at the whole world from outside.
-- python tools/shot.py world_neon/poster --strip 2 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local ID, PLACE, TOP = "neon", 3, 4.6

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
	local Laws, Sky, Worlds = s.Content.Laws, s.Content.Sky, out.kernel:Get("Worlds")
	local plot = Sky.plot(1)
	local way = Sky.way({
		from = (plot * CFrame.new(20, 6, -34)).Position,
		to = (plot * CFrame.new(38, 1, 2)).Position,
		top = TOP,
	})
	Worlds:Begin(way, { opens = false })
	local now = way:Crossing(PLACE) - 0.05
	for t = now - 1.5, now, 1 / 30 do
		Worlds:Climb(t)
		s:Step(1 / 30, 1 / 30)
	end
	s.Core.Stage.World(ID, 0)
	s:Step(0.1)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local floor, top = Laws.floorStuds(PLACE), Laws.floorStuds(PLACE + 1)
	local high = floor + (top - floor) * 0.4
	local V = Vector3.new
	for _, view in
		{
			{ "poster", V(26, high + 34, 150), V(0, high + 52, 0), 52, V(-34, high + 34, 74) },
			{ "poster from below", V(-70, high - 40, 150), V(0, high + 44, 0), 60, V(44, high + 20, 60) },
			{ "from the way", V(150, high - 90, 190), V(0, high + 30, 0), 70, V(100, high - 60, 130) },
			{ "whole", V(300, floor + 120, 330), V(0, floor + 280, 0), 80 },
		} :: { any }
	do
		s:Camera(CFrame.lookAt(view[2], view[3]), view[4])
		for _ = 1, 100 do
			Worlds:Climb(now)
			s:Step(1 / 30, 1 / 30)
		end
		local flyer = view[5]
			and s:Avatar(
				CFrame.lookAt(view[5], view[5] + V(0.5, 1, -0.6)) * CFrame.Angles(math.rad(-90), 0, 0)
			)
		s:Shot(view[1])
		if flyer then
			flyer:Destroy()
		end
	end
	print("parts", (Stack:Count()))
end
