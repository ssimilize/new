-- Home through Kaiju Bay: from above, through its floor, past the trains. "all" or one of: roof, trains, under.
-- python tools/shot.py world_kaiju/dive --strip 3 --size 1136x640
local ID, PLACE, TOP = "kaiju", 2, 2.9
local WHAT = "all"

return function(s)
	local out, h, player = s:Play(
		{ systems = { "pets", "worlds" }, clients = { "worlds", "world_toon", "world_clay", "world_" .. ID } },
		function() end
	)
	local Dreams = out:require(s.game:GetService("ReplicatedStorage").Content.Dreams)
	-- Only this one, whatever day it is.
	for _, row in Dreams.All do
		if row.id == ID then
			Dreams.List, Dreams.FLOORS = { row }, { PLACE }
		end
	end
	local Kit, Stack = s.Core.World.Kit, s.Core.World.Stack
	h:Section(player, "Worlds").open = 9
	-- The three largest of the player hold the mask.
	for line, kg in { staticat = 60, budling = 900, cometkit = 9000 } do
		h:System("Pets"):Welcome(player, line)
		local pet = h:Section(player, "Pets").pets[line]
		pet.eaten, pet.shown = s.Content.Laws.eatenFor(kg, 0), s.Content.Laws.form(kg)
	end
	h.kernel.State:Dirty(player, { "profile", "Pets", "pets" })
	h.kernel.State:Dirty(player, { "profile", "Worlds", "open" })
	h.kernel.State:FlushAll()
	Stack:Wear(0, 9)
	s.Core.Stage.World(ID, 0)
	s:Step(0.1)
	Kit:Ready(Kit:Names(ID), 100)
	Kit:Ready(Kit:Names("toon"), 100) -- the land goes on into the haze; half built it was a green slab with an edge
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
	-- Straight to the top: the climb has its own scene.
	Worlds:Begin(way, { opens = false })
	for t = way.Climb - 1, way.Climb, 1 / 10 do
		Worlds:Climb(t)
		s:Camera(way:Up(t), 80)
		s:Step(1 / 10, 1 / 10)
	end
	way:Rocket(PLACE + 0.95)
	Worlds:Turn(way, 2)
	local gate = way:Falling(PLACE) :: number
	local t, frame, broken = 0, 1 / 30, false
	local function go(stop: number, label: string)
		while t < stop do
			t = math.min(t + frame, stop)
			if t >= gate and not broken then
				broken = true
				Stack:Burst(PLACE, way:Down(gate), false)
			end
			Worlds:Fall(t)
			local at = way:Down(t)
			local look = at.LookVector
			local pitch = math.clamp(math.asin(look.Y), -math.rad(68), math.rad(52))
			local aim = Vector3.new(look.X, 0, look.Z).Unit * math.cos(pitch)
				+ Vector3.yAxis * math.sin(pitch)
			s:Camera(CFrame.lookAt(at.Position - aim * 22, at.Position) * CFrame.new(0, 3, 0), 84)
			s:Step(frame, frame)
		end
		local flyer = s:Avatar(way:Down(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%s: %.1f s, z %.2f", label, t, way:DownZ(t)))
		flyer:Destroy()
	end
	-- By its height: the moments are built anew when the way turns, so a time read here would be the old one's.
	local trains = 0
	while way:DownZ(trains) > PLACE - 0.5 do
		trains += 1 / 60
	end
	-- "roof": just under the floor above, and a third of the way down.
	local roof = {}
	for i, z in { PLACE - 0.05, PLACE - 0.3 } do
		roof[i] = 0
		while way:DownZ(roof[i]) > z do
			roof[i] += 1 / 60
		end
	end
	local list = {
		{ "roof", roof[1] },
		{ "roof", roof[2] },
		{ "trains", trains - 0.45 },
		{ "trains", trains - 0.2 },
		{ "trains", trains + 0.1 },
		{ "under", gate - 0.18 },
		{ "under", gate + 0.35 },
	}
	for _, one in list do
		if WHAT == "all" or WHAT == one[1] then
			go(one[2], one[1])
		end
	end
	print(string.format("%.1f s home, trains at %.1f, floor at %.1f", way.Dive, trains, gate))
end
