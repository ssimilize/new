-- The games of Plush Hills, as one rides up to them. python tools/shot.py tasks/plush --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "pillow_scale", at = { 0, 52 }, size = 1, lights = 3 })
	s:Shot("pillow scale")
	for _, row in
		{
			{ "lint_house", 6, 46, 1 },
			{ "three_cushions", 2, 34, 1 },
			{ "hem_race", 6, 34, 1 },
			{ "linty_prints", 0, 30, 1 },
			{ "belly_look", 0, -60, 2 },
		}
	do
		f:At(row[1], row[2], row[3], row[4])
		s:Shot((string.gsub(row[1], "_", " ")))
	end
end
