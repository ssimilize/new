-- All scenes of Plush in one run, one after the other in one world: one place in the queue instead of four. What fails is said, the others go on.
-- python tools/shot.py plush/all --size 568x320 --scale 1 --strip 4
return function(s)
	local scenes = {
		{ "lining", require("./lining.scene") },
		{ "pals", require("./pals.scene") },
		{ "hands", require("./hands.scene") },
		{ "mother", require("./mother.scene") },
		{ "seek", require("./seek.scene") },
	}
	local wrong = {}
	for _, row in scenes do
		local began = os.clock()
		local ok, why = pcall(row[2], s)
		if not ok then
			table.insert(wrong, row[1] .. ": " .. tostring(why))
		end
		print(string.format("plush/%s %s, %.0f s", row[1], if ok then "ok" else "BROKE", os.clock() - began))
	end
	for _, why in wrong do
		print(why)
	end
end
