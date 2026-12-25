-- Golden ones close by: bodies whose head lies in the part "face" wear the coat from ear to paw, eyes and mouth stay theirs.
--		python tools/line.py stuff + shot critters_golden --strip 2 --size 900x506 --scale 1 --out build/shots/golden
return function(s)
	local C = s.Core.Critters
	require(s.c.core.Cover).Share = function() -- nobody plays here: a body may take its seconds in one go
		return 2
	end
	local pets = {}
	local function put(shapes, z)
		for i, shape in shapes do
			local line, form, stuff = table.unpack(shape)
			local pet =
				C.New({ line = line, form = form, stuff = stuff, size = 4, still = true, role = "wild" })
			pet:Place(CFrame.new((i - (#shapes + 1) / 2) * 5, 0, z) * CFrame.Angles(0, math.pi - 0.35, 0))
			table.insert(pets, pet)
		end
	end
	put({
		{ "mochibun", 1, "plush" },
		{ "tinselkit", 1 },
		{ "pengling", 1, "jelly" },
		{ "drizzlet", 1, "ink" },
	}, 0)
	put({ { "aurowl", 1, "plush" }, { "aurowl", 1 }, { "aurowl", 1, "ink" }, { "budling", 1, "plush" } }, -7)
	s:Camera(CFrame.lookAt(Vector3.new(0, 7, 15), Vector3.new(0, 1.8, -3)), 50)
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
	for _, coat in { "frost", "golden" } do
		C.Ahead(coat, 5)
		s:Step(2)
		for _, pet in pets do
			pet:Coat(coat, true)
		end
		s:Step(0.9)
		s:Shot(coat)
	end
	-- All 36 in plush and in the weather with the most shine: nothing may have a white spot.
	for _, pet in pets do
		pet:Destroy()
	end
	pets = {}
	for i, row in require(game:GetService("ReplicatedStorage").Content.Lines).List do
		local pet = C.New({ line = row.id, form = 1, stuff = "plush", size = 3, still = true, role = "wild" })
		local column, back = (i - 1) % 9, (i - 1) // 9
		pet:Place(CFrame.new((column - 4) * 4.4, back * 2.6, -back * 5) * CFrame.Angles(0, math.pi, 0))
		pets[i] = pet
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 14, 26), Vector3.new(0, 4.5, -6)), 50)
	for _ = 1, 90 do
		s:Step(1)
		local all = true
		for _, pet in pets do
			all = all and pet.mesh ~= nil
		end
		if all then
			break
		end
	end
	s:Shot("all in plush")
	for _, pet in pets do
		pet:Coat("frost", true)
	end
	s:Step(3)
	s:Shot("all in plush, frost")
end
