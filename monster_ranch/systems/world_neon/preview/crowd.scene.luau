-- The singer as her crowd sees her: from the last row of a record, over the heads of the fans, at eye height.
-- python tools/shot.py world_neon/crowd --strip 2 --size 1136x640
local ID, PLACE = "neon", 3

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
	Stack:Show(PLACE - 0.6)
	for _ = 1, 40 do
		s:Step(0.1)
	end
	local idol = Stack._rows[PLACE].place.Data.idol
	local her = idol.home.Position + Vector3.new(0, 62 * idol.scale, 0)
	-- The two records whose people stand nearest to her height.
	local spots = {}
	for _, record in Stack._rows[PLACE].layers.body.things do
		local thing = record.instance
		if thing and string.find(thing.Name, "neon/fan_", 1, true) then
			table.insert(spots, thing:GetPivot().Position)
		end
	end
	table.sort(spots, function(a, b)
		return math.abs(a.Y + 60 - her.Y) < math.abs(b.Y + 60 - her.Y)
	end)
	for index, back in { 26, 20, 34 } do
		local spot = spots[index]
		if spot then
			local away = ((spot - her) * Vector3.new(1, 0, 1)).Unit
			local eye = spot + away * back + Vector3.new(0, 11, 0)
			s:Camera(CFrame.lookAt(eye, her:Lerp(spot, 0.12)), 62)
			s:Step(0.5)
			s:Step(0.1)
			s:Camera(CFrame.lookAt(eye, her:Lerp(spot, 0.12)), 62)
			s:Shot("crowd " .. index)
		end
	end
end
