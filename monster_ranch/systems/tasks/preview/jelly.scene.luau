-- The games of Jelly Lagoon, as one rides up to them. python tools/shot.py tasks/jelly --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "wobble_scale", at = { 0, 52 }, size = 1, lights = 3 })
	s:Shot("wobble scale")
	for _, row in
		{
			{ "syrup_house", 6, 46, 1 },
			{ "three_drops", 2, 34, 1 },
			{ "ring_race", 6, 34, 1 },
			{ "sugar_sack", 4, 30, 1 },
			{ "lagoon_look", 0, -60, 2 },
		}
	do
		f:At(row[1], row[2], row[3], row[4])
		s:Shot((string.gsub(row[1], "_", " ")))
	end
end
