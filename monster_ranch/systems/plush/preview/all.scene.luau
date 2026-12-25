-- The scenes of Plush in one world, one after the other: one place in the queue instead of four. What fails is said, the others go on.
-- python tools/shot.py plush/all --size 568x320 --scale 1 --strip 4       the lining, the mother, the three friends, the needle
-- python tools/shot.py plush/over --limit 900 --size 568x320 --scale 1 --strip 4      hands, hide and seek, the slope
local HALVES = {
	all = {
		{ "lining", require("./lining.scene") },
		{ "mother", require("./mother.scene") },
		{ "pals", require("./pals.scene") },
		{ "climb", require("./climb.scene") },
	},
	over = {
		{ "over", require("./over.scene") },
		{ "seek", require("./seek.scene") },
		{ "hands", require("./hands.scene") },
	},
}
local LONG = { all = 320, over = 760 } -- seconds of the PC; tools/shot.py stops a run after 420 or --limit, loading and all

return function(s, half: string?)
	local w = require("../../../labs/plush/Setup")(s)
	w.till = os.clock() + LONG[half or "all"]
	local wrong = {}
	for _, row in HALVES[half or "all"] do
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
