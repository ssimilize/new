-- Four of the six ways, one after the other in one world: one place in the line instead of four. The braggart needs the ring and the
-- cloud with ears the clouds: they have scenes of their own.
-- python tools/shot.py chords/all --size 568x320 --scale 2 --strip 4 --limit 2400
return function(s)
	require("./Set")(s, {
		keep = true,
		lights = 3,
		hour = 21,
		friends = { { "budling", "ink", 1 }, { "staticat", "ink", 1 }, { "inklet", "ink", 1 } },
	})
	for index, scene in
		{
			require("./yawn.scene"),
			require("./twin.scene"),
			require("./note.scene"),
			require("./exchange.scene"),
		}
	do
		local ok, why = pcall(scene, s)
		print(`number {index}: {if ok then "ok" else why}`)
	end
end
