return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	W.part(V(900, 1, 900), CFrame.new(0, -0.5, 0), W.hex(0x5FC843))
	local list = {
		"gravitoad",
		"nullkit",
		"yetikit",
		"pebblet",
		"mudpuff",
		"cindlet",
		"tinselkit",
		"lanternling",
		"bubblin",
		"prismite",
		"orbiton",
		"wyrmlet",
		"budling",
		"inklet",
		"cometkit",
		"mossbun",
		"brassling",
		"mochibun",
		"drizzlet",
		"floelet",
		"castlet",
		"twinklet",
		"aurowl",
		"dawnling",
	}
	for i, id in list do
		W.pet(
			id,
			4,
			10,
			CFrame.new(((i - 1) % 8) * 15 - 52, 0, ((i - 1) // 8) * -26) * CFrame.Angles(0, rad(170), 0)
		)
	end
	W.cam(V(0, 26, 62), V(0, 5, -18), 58)
	s:Step(1.5)
	s:Shot("a")
end
