-- Through Star Academy, as a flyer sees it: foot, on the way, the three moments, the ceiling, the dive.
-- python tools/shot.py world_academy/climb --strip 3 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local ID, PLACE, TOP = "academy", 3, 4.6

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
	local t, frame = from - 1.6, 1 / 30
	local function go(stop: number, label: string)
		if stop <= t + 0.03 then
			return -- that moment is past, or it would be the same picture again
		end
		while t < stop do
			t = math.min(t + frame, stop)
			Worlds:Climb(t)
			local at = way:Up(t)
			-- Behind the flyer and a little below, never steeper than 52 degrees up.
			local look = at.LookVector
			local pitch = math.clamp(math.asin(look.Y), -math.rad(68), math.rad(52))
			local aim = Vector3.new(look.X, 0, look.Z).Unit * math.cos(pitch)
				+ Vector3.yAxis * math.sin(pitch)
			s:Camera(CFrame.lookAt(at.Position - aim * 22, at.Position) * CFrame.new(0, -3, 0), 80)
			s:Step(frame, frame)
		end
		local flyer = s:Avatar(way:Up(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%s: %.1f s", label, t))
		flyer:Destroy()
	end
	go(from - 0.4, "the floor from below")
	go(from - 0.05, "breath")
	go(from + 0.25, "foot")
	local row = Stack._rows[PLACE]
	for _, one in table.clone(row.moments or {}) do
		local at = one.at
		go(at.t - 1.4, "before " .. one.moment.name)
		go(at.t - 0.7, one.moment.name)
		go(at.t - 0.42, one.moment.name)
		go(at.t - 0.22, one.moment.name)
		go(at.t + 0.02, one.moment.name)
	end
	go(gate - 0.9, "under the ceiling")
	go(gate - 0.35, "the ceiling")
	print(string.format("%.1f s in this world, parts %d", gate - from, (Stack:Count())))
end
