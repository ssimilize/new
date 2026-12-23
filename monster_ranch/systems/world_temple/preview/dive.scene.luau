-- Home through Temple of the Winds: from above, through its floor. "all" or one of: in, wreath, floor, under.
-- python tools/shot.py world_temple/dive --strip 3 --size 1136x640
local ID, PLACE, TOP = "temple", 3, 3.9
local WHAT = "all"

return function(s)
	local out, h, player = s:Play({
		systems = { "pets", "worlds" },
		clients = { "worlds", "world_toon", "world_jelly", "world_plush", "world_" .. ID },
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
	go(gate * 0.3, "roof")
	-- Its moments are put up when the flyer turns.
	local wreath = Stack._rows[PLACE].moments[1].at.t
	for _, one in
		{
			{ wreath - 1.3, "in" },
			{ wreath - 0.8, "wreath" },
			{ wreath - 0.45, "wreath" },
			{ wreath - 0.15, "wreath" },
			{ gate - 0.35, "floor" },
			{ gate + 0.35, "under" },
		}
	do
		if WHAT == "all" or WHAT == one[2] then
			go(one[1], one[2])
		end
	end
	print(string.format("%.1f s home, wreath at %.1f, floor at %.1f", way.Dive, wreath, gate))
end
