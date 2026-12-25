-- She sits on the square: cold, with one light more, rose, gold, and at night.
-- python tools/shot.py warm/square --size 568x320 --scale 2 --strip 2 --limit 1200
return function(s)
	local w = require("../tests/Film")(s, { warm = 0.02, others = 2 })
	local V = Vector3.new
	w.Live(1)
	w.Eye("as the player sees her")
	w.Shot("cold", V(4, 3.2, 13), V(0, 3, 0), 40)
	local hour = w.see()
	for _, one in { { 0.47, "rose" }, { 0.86, "gold" } } do
		hour.warm = one[1]
		w.h.kernel.State:DirtyGlobal({ "Warm", "now" })
		w.Live(3)
		w.Shot(one[2], V(-5, 3.6, 15), V(0, 3.4, 0), 44)
	end
	w.Shot("from the road", V(20, 26, 170), V(0, 10, 0), 50)
end
