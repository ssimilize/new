-- What the nine stuffs do in the ring. python tools/shot.py ring/stuffs --size 568x320 --scale 1 --strip 3
return function(s)
	require("../tools/Spells")(
		s,
		{ "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" },
		{ stuffs = true }
	)
end
