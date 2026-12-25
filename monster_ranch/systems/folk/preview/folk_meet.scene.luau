-- Face to face: the nine champions and the camps of the three lands of the first release, as large as she meets them.
--   python tools/shot.py folk/folk_meet --strip 4 --size 568x320 --limit 3000
return function(s)
	for _, land in { "toon", "jelly", "plush" } do
		require("./folk_seen.scene")(s, land, nil, true)
	end
end
