-- A weather goes over thirty wild ones: as they are, the front in the middle of them, and then all ten looks one after the other.
--		python tools/line.py stuff + shot critters_weather --strip 4 --size 568x320 --scale 1 --out build/shots/weather
return function(s)
	local C = s.Core.Critters
	require(s.c.core.Cover).Share = function() -- nobody plays here: a body may take its seconds in one go
		return 2
	end
	local SHAPES = {
		{ "staticat", 2, "ink" },
		{ "mochibun", 1, "ink" },
		{ "budling", 3, "ink" },
		{ "staticat", 1, "jelly" },
		{ "inklet", 2, "jelly" },
		{ "mochibun", 2, "plush" },
		{ "aurowl", 1, "plush" },
		{ "budling", 1, "ink" },
	}
	local HIGH = { 2, 3.4, 5.5, 2, 3.4, 3.4, 2.4, 2 }
	local pets = {}
	for i = 1, 30 do
		local shape = (i * 5) % #SHAPES + 1
		local line, form, stuff = table.unpack(SHAPES[shape])
		local row, place = (i - 1) // 6, (i - 1) % 6
		local pet = C.New({
			line = line,
			form = form,
			stuff = stuff,
			size = HIGH[shape],
			own = false,
			still = true,
			role = "wild",
		})
		pet:Place(
			CFrame.new((place - 2.5) * (5.4 + row * 1.6) + (row % 2) * 2, 0, -row * 8)
				* CFrame.Angles(0, math.pi + 0.7 * math.sin(i * 2.3), 0)
		)
		pets[i] = pet
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 9, 24), Vector3.new(0, 2.6, -8)), 50)
	for _ = 1, 60 do
		s:Step(1)
		local all = true
		for _, pet in pets do
			all = all and pet.mesh ~= nil
		end
		if all then
			break
		end
	end
	s:Shot("as they are")
	for n, coat in require(game:GetService("ReplicatedStorage").Content.Coats).List do
		local since = os.clock()
		C.Ahead(coat.id, 5)
		s:Step(2)
		local stats = C.Stats()
		print(
			coat.id,
			stats.painted,
			"pictures",
			string.format("%.1f MB, %.2f s", stats.coats, os.clock() - since)
		)
		if n == 1 then
			for _, pet in pets do
				if pet.place.X < 0 then
					pet:Coat(coat.id, true)
				end
			end
			s:Step(0.1)
			s:Shot("the front of " .. coat.id)
		end
		for _, pet in pets do
			pet:Coat(coat.id, true)
		end
		s:Step(0.9)
		s:Shot(coat.id)
	end
end
