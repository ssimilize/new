-- The hill as pictures; she and her kite are in every one: ropes into the clouds, the tail, a gust the trees announce, torn, the hay.
-- python tools/shot.py kites/hill --size 1136x640
return function(s)
	local w = require("./Set")(s, { hour = 16.5, seed = 7 })
	w.Hold(1)
	w.Live(9, "good")
	w.Eye(Vector3.new(44, 15, -52), Vector3.new(-6, 62, 70), 74)
	w.Shot("ropes into the clouds")
	w.Live(20, "good")
	w.Eye(Vector3.new(-26, 7, -20), Vector3.new(-6, 17, 26), 60)
	w.Shot("the tail grows")
	w.Eye(nil)
	-- too small for the next gust
	local gusts = w.Wind.gusts(w.see.seed, w.see.till - w.see.from)
	local next = w.Wind.next(gusts, w.Now() + 1.5)
	w.Live(next.at - w.Now() - 0.35, "good")
	w.Size(0)
	w.Live(0.3)
	w.Shot("the trees say it")
	w.Live(1.35)
	w.Shot("torn")
	w.Live(1.5)
	w.Shot("in the hay, as she sees it")
	-- from beyond the heap: the legs kick in front, she laughs behind
	w.Eye(Vector3.new(17, 17, 86), Vector3.new(-3, 6, 34), 56)
	w.Live(0.1)
	w.Shot("in the hay")
end
