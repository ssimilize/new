-- Through Kaiju Bay, as a flyer sees it: foot, on the way, the three moments, the ceiling.
-- python tools/shot.py world_kaiju/climb --strip 3 --size 1136x640
-- The real client of worlds flies here, without the flight: way, camera and flyer are made below.
local ID, PLACE, TOP = "kaiju", 2, 4.4
local WHAT = "all" -- or: ceiling, foot, roofs, sneeze, mask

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
	local broken
	local function go(stop: number, label: string)
		while t < stop do
			t = math.min(t + frame, stop)
			if t >= from and not broken then
				broken = true -- flight does this in the game
				Stack:Burst(PLACE, way:Up(from), true)
			end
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
		if label == "" then
			return
		end
		local flyer = s:Avatar(way:Up(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%s: %.1f s, z %.2f", label, t, way:UpZ(t)))
		flyer:Destroy()
	end
	local function wants(name: string): boolean
		return WHAT == "all" or WHAT == name
	end
	if wants("ceiling") then
		go(from - 0.42, "ceiling")
	end
	go(from + 0.05, "")
	if wants("foot") then
		go(from + 0.16, "foot")
	end
	local row = Stack._rows[PLACE]
	local function parts()
		local all = 0
		for kind, layer in row.layers do
			local sum, names = 0, {}
			for _, record in layer.things do
				local n = if record.parts then record.parts() else 0
				if n > 0 then
					local name = string.gsub(record.instance.Name, "kaiju/", "")
					sum += n
					names[name] = (names[name] or 0) + n
				end
			end
			all += sum
			local list = {}
			for name, n in names do
				table.insert(list, name .. " " .. n)
			end
			table.sort(list)
			print(kind, sum, table.concat(list, ", "))
		end
		print("parts of this world", all)
	end
	if WHAT == "all" or WHAT == "foot" then
		parts()
	end
	local WHEN = {
		roofs = { -0.45, -0.1 },
		sneeze = { -0.95, -0.55, -0.3, -0.05 },
		mask = { -1.2, -0.75, -0.35, 0.05 },
	}
	local stops = {}
	for _, one in row.moments or {} do
		for _, when in if wants(one.moment.name) then WHEN[one.moment.name] else {} do
			table.insert(stops, { one.at.t + when, string.format("%s %.2f", one.moment.name, when) })
		end
	end
	table.sort(stops, function(a, b)
		return a[1] < b[1]
	end)
	for _, stop in stops do
		go(stop[1], stop[2])
	end
	print(string.format("%.1f s in this world", gate - from))
end
