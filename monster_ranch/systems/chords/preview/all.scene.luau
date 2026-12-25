-- Five of the six ways, one after the other in one world: one place in the line instead of five. The yawn needs the night: chords/yawn.
-- python tools/shot.py chords/all --size 568x320 --scale 2 --strip 4 --limit 2400
return function(s)
	require("./Set")(s, {
		keep = true,
		lights = 3,
		hour = 10,
		friends = { { "budling", "ink", 1 }, { "staticat", "ink", 1 }, { "inklet", "ink", 1 } },
		server = { "ring", "clouds" },
		client = { "ring", "clouds" },
	})
	for name, scene in
		{
			require("./braggart.scene"),
			require("./eared.scene"),
			require("./twin.scene"),
			require("./note.scene"),
			require("./exchange.scene"),
		}
	do
		local ok, why = pcall(scene, s)
		if not ok then
			print("scene " .. name .. ": " .. tostring(why))
		end
	end
end
