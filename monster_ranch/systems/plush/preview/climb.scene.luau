-- The climbing toys: up the plaster of her sole to under the toes, up the scarf of the three friends, and on the needle.
-- python tools/shot.py plush/climb --size 568x320 --scale 1 --strip 2
-- The starts are those of labs/plush/climb, which says how high every size gets.
return function(s)
	local w = require("../../../labs/plush/Setup")(s)
	local N = w.Config.NEEDLE
	local function bathed(size: number)
		w.size(size)
		w.Mount:Dip(w.player, "plush")
	end
	local function high(least: number, what: string)
		local x, z = w.Config.at(N.x, N.z)
		print(
			string.format(
				"%s: at %.0f, the grass of the tower at %.0f",
				what,
				w.at().Y,
				w.h:System("Land"):Height(x, z)
			)
		)
		assert(w.at().Y > least, what .. " is only at " .. math.floor(w.at().Y))
	end
	-- Her sole, from the east, where the plaster hangs.
	bathed(1)
	w.put(490, -62)
	w.walk(-1, 0, 2.5)
	w.view(-1, 0, 6)
	s:Shot("up her sole")
	w.walk(-1, 0, 4.5)
	high(75, "under her toes")
	w.look({ 560, 70, 40 }, { 440, 70, -62 }, 60)
	s:Shot("under her toes")
	-- The three friends, from the west, where the scarf hangs.
	bathed(1)
	w.put(212, -380)
	w.walk(1, 0, 14)
	high(120, "on the scarf")
	w.view(1, 0, 4)
	s:Shot("on the scarf")
	w.look({ 60, 190, -120 }, { 330, 190, -380 }, 64)
	s:Shot("the whole tower")
	-- Still on top: the needle comes out of its cushion.
	w.put(N.x + 10, N.z, 370)
	w.walk(0, 0, N.still + 2)
	assert(w.Mount:Busy(w.player) == "needle", "no needle: " .. tostring(w.Mount:Busy(w.player)))
	w.view(0.6, -1, 10)
	s:Shot("on the needle")
	w.walk(0, 0, N.seconds)
	assert(w.Mount:Busy(w.player) == nil, "the needle keeps her")
end
