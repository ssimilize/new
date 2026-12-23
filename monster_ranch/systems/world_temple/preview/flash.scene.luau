-- Temple of the Winds in one flight up (or home: HOME = true), a picture every 1/15 of a second, small: what tools/flashes.py counts.
-- python tools/shot.py world_temple/flash --strip 0 --size 256x144 --scale 1 --out <folder>, then python tools/flashes.py <folder> 15
local ID, PLACE, TOP = "temple", 3, 4.6
local HOME = false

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
	local t, frame, index = 0, 1 / 30, 0
	local function look(at: CFrame, up: number)
		local ahead = at.LookVector
		local pitch = math.clamp(math.asin(ahead.Y), -math.rad(68), math.rad(52))
		local aim = Vector3.new(ahead.X, 0, ahead.Z).Unit * math.cos(pitch) + Vector3.yAxis * math.sin(pitch)
		s:Camera(CFrame.lookAt(at.Position - aim * 22, at.Position) * CFrame.new(0, up, 0), 80)
		s:Step(frame, frame)
		index += 1
		if index % 2 == 0 then
			s:Shot(string.format("%.2f s", t))
		end
	end
	Worlds:Begin(way, { opens = false })
	if not HOME then
		local gate = way:Crossing(PLACE + 1)
		t = way:Crossing(PLACE) - 0.5
		while t < gate + 0.3 do
			t += frame
			Worlds:Climb(t)
			look(way:Up(t), -3)
		end
		return
	end
	for up = way.Climb - 1, way.Climb, 1 / 10 do
		Worlds:Climb(up)
		s:Camera(way:Up(up), 80)
		s:Step(1 / 10, 1 / 10)
	end
	way:Rocket(PLACE + 0.95)
	Worlds:Turn(way, 2)
	local gate, broken = way:Falling(PLACE) :: number, false
	while t < gate + 0.4 do
		t += frame
		if t >= gate and not broken then
			broken = true
			Stack:Burst(PLACE, way:Down(gate), false)
		end
		Worlds:Fall(t)
		look(way:Down(t), 3)
	end
end
