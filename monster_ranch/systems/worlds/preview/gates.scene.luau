-- Every floor the first time somebody comes: what the second looks like in which the picture holds its breath. Nothing
-- may fill it with one colour. python tools/shot.py worlds/gates --strip 4 --size 852x480
local STOPS = { -0.25, 0.3, 0.9, 1.35 } -- seconds from the beginning of the breath

return function(s)
	local out
	local clients, ids = { "worlds", "flight" }, {}
	for _, row in s.Content.Worlds.List do
		table.insert(clients, "world_" .. row.id)
		table.insert(ids, row.id)
	end
	s:Play({ systems = { "pets", "worlds", "eggs", "flight" }, clients = clients }, function(c)
		out = c
	end)
	local Worlds, Sky = out.kernel:Get("Worlds"), s.Content.Sky
	local Film = out:require(out.systems:FindFirstChild("Flight").Film)
	local plot = Sky.plot(1)
	for place = 3, #ids do
		for _, id in { ids[place - 1], ids[place], ids[place + 1] } do
			s.Core.World.Kit:Ready(s.Core.World.Kit:Names(id), 100)
		end
		local way = Sky.way({
			from = (plot * CFrame.new(20, 6, -34)).Position,
			to = (plot * CFrame.new(38, 1, 2)).Position,
			top = place + 0.6,
		})
		Worlds:Begin(way)
		local gate = way:Crossing(place) :: number
		local view = {
			Frame = way:Up(0),
			X = 0,
			Y = 0,
			VX = 0,
			Speed = 0.6,
			Roll = 0,
			Over = 0,
			Turn = 0,
			Lift = 0,
			Tide = 0,
			Hole = 0,
			Near = 0,
			Ground = 0,
			Aside = 1,
		}
		local film = Film.climb(view, false)
		local t, held, since = math.max(0, gate - 6), 0, nil
		s:Step(2)
		local function go(stop: number)
			while (since or -math.huge) < stop - 1e-6 and (since or t - gate + 0.5) < stop - 1e-6 do
				local frame = if t < gate - 2 then 1 / 10 else 1 / 30
				if since then
					since += frame
				end
				if held > 0 then
					held -= frame
				else
					t += frame
				end
				local beside = t - gate
				local hole = math.max(
					0,
					1 - (if beside < 0 then -beside / 0.55 else math.max(0, beside - 0.12) / 0.35)
				)
				view.Frame, view.Hole = way:Up(t), hole * hole * (3 - 2 * hole)
				local hold = Worlds:Climb(t)
				if hold and t > gate - 1 then
					held, since = hold, 0
				elseif hold then
					held = 0 -- the floors below are new, too: nobody waits there
				end
				local cframe, fov = film(frame)
				s:Camera(cframe, fov)
				s:Step(frame, frame)
			end
		end
		for _, stop in STOPS do
			go(stop)
			local flyer = s:Avatar(way:Up(t) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -2.5, 0))
			s:Shot(string.format("%s %.2f", ids[place], stop))
			flyer:Destroy()
		end
		Worlds:Home()
	end
end
