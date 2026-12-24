-- All sixteen pairs of sizes as they stand before the clash, with families that are hard to film: one that floats, one with a
-- crown, one with huge eyes at the top of its head, a long one. Who is who, how large, and are all eyes there?
--   python tools/line.py ring + shot ring/sixteen --size 568x320 --scale 1 --strip 4
return function(s)
	require("../tools/Pairs").rest(s, {
		mine = { "staticat", "inklet", "castlet", "cometkit" },
		its = { "tempestray", "gravitoad", "budling", "yetikit" },
	})
end
