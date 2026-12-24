-- Every meeting of two sizes and both its ends, four moments each.
--   python tools/line.py ring + shot ring/clashes --size 568x320 --scale 1 --strip 4
return function(s)
	require("../tools/Pairs").show(s, {
		{ 3, 2, 0 },
		{ 0, 3, 0 },
		{ 3, 2, 1 },
		{ 3, 1, 1 },
		{ 2, 1, 1 },
		{ 1, 0, 1 },
		{ 0, 2, 1 },
		{ 0, 3, 1 },
		{ 0, 0, 1 },
		{ 1, 1, 1 },
		{ 2, 2, 1 },
		{ 3, 3, 1 },
	}, { 0.02, 0.24, 0.5, 0.86 })
end
