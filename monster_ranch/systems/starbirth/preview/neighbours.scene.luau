-- Everybody under everybody's sky: the own ranch and two neighbours with their constellations, by day and by night.
return function(s)
	local Lines = s.Content.Lines
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "starbirth" },
		clients = { "pets", "ranch", "starbirth" },
	}, function(_, h, player)
		local function sky(p, from: number, count: number)
			local rows = {}
			for n = 1, count do
				rows[Lines.List[(from + n * 5) % #Lines.List + 1].id] = { stars = 1 + n % 4, slot = n }
			end
			h:Section(p, "Starbirth").sky = rows
			h.kernel.State:Dirty(p, { "profile", "Starbirth", "sky" })
		end
		sky(player, 0, 7)
		for index = 1, 2 do
			local mate = h:Join(700 + index, "Mate" .. index)
			sky(mate, index * 3, 8)
		end
		h.kernel.State:FlushAll()
		h:Advance(4)
	end)
	s:Step(4)
	local plot = s.Content.Sky.plot(1)
	local night
	for _, time in { "day", "night" } do
		if time == "night" then
			night = s.Core.Stage.Light:Push("birth", nil, 0.1)
		end
		s:Camera(plot * CFrame.new(0, 7, 40) * CFrame.Angles(math.rad(26), 0, 0), 78)
		s:Step(0.6)
		s:Shot("my sky, " .. time)
		s:Camera(
			plot
				* CFrame.new(0, 7, 0)
				* CFrame.Angles(0, math.rad(-80), 0)
				* CFrame.Angles(math.rad(16), 0, 0),
			78
		)
		s:Step(0.3)
		s:Shot("towards a neighbour, " .. time)
	end
	night:Release(0)
	warn("problems: " .. table.concat(c:Problems(), " | "))
end
