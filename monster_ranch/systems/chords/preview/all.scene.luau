-- All six ways, one after the other in one world: one place in the line instead of six. The cloud comes last, it wants eight lights.
-- python tools/shot.py chords/all --size 568x320 --scale 2 --strip 4 --limit 3000
return function(s)
	require("../tests/Set")(s, {
		keep = true,
		lights = 3,
		hour = 21,
		friends = { { "budling", "ink", 1 }, { "staticat", "ink", 1 }, { "inklet", "ink", 1 } },
		server = { "ring", "clouds" },
		client = { "ring", "clouds" },
	})
	for index, scene in
		{
			require("./yawn.scene"),
			require("./twin.scene"),
			require("./braggart.scene"),
			require("./note.scene"),
			require("./exchange.scene"),
			require("./eared.scene"),
		}
	do
		local ok, why = pcall(scene, s)
		print(`number {index}: {if ok then "ok" else why}`)
	end
end
