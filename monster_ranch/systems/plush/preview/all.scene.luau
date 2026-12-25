-- All scenes of Plush in one run, one after the other in one world: one place in the queue instead of four. What fails is said, the others go on.
-- python tools/shot.py plush/all --size 568x320 --scale 1 --strip 4
return function(s)
	local scenes = {
		{ "lining", require("./lining.scene") },
		{ "mother", require("./mother.scene") },
		{ "pals", require("./pals.scene") },
		{ "hands", require("./hands.scene") },
		{ "seek", require("./seek.scene") },
		{ "over", require("./over.scene") },
		{ "climb", require("./climb.scene") },
	}
	local wrong, first = {}, os.clock()
	for _, row in scenes do
		-- tools/shot.py stops a run after 420 seconds and then has nothing: rather a scene less than no picture at all.
		if os.clock() - first > 290 then
			print("plush/" .. row[1] .. " left out, the time is over")
			continue
		end
		local began = os.clock()
		local ok, why = pcall(row[2], s, true)
		if not ok then
			table.insert(wrong, row[1] .. ": " .. tostring(why))
		end
		print(string.format("plush/%s %s, %.0f s", row[1], if ok then "ok" else "BROKE", os.clock() - began))
	end
	for _, why in wrong do
		print(why)
	end
end
