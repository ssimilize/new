-- Uncle Bob by night: his belly shines, the wake shines behind him, somebody fishes.
-- python tools/shot.py raft/night --size 568x320 --scale 2 --strip 3
return function(s)
	local w = require("./Set")(s, { hour = 21.5, more = 2 })
	s:PaintedSky()
	w.On(w.p, 8, 14, 0)
	w.On(w.others[1], -7, 14, 0)
	w.On(w.others[2], 26, 6, -1.57)
	w.Ready()
	w.Go(9)
	w.Look({ 84, 40, 96 }, { 0, 8, -10 }, 55)
	w.Shot("the belly shines")
	w.Look({ 0, 26, 40 }, { 0, 22, -40 }, 66)
	w.Shot("a place to sit")
	w.h:Call(w.others[2], "Raft.Line", { on = true })
	w.Go(3)
	w.Look({ 58, 16, 34 }, { 20, 6, 4 }, 52)
	w.Shot("a tail in the water")
end
