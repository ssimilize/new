-- Two on one hill who touch noses.  python tools/shot.py kites/noses --size 1136x640
return function(s)
	local w = require("./Set")(s, { hour = 15, seed = 7 })
	local friend = w.h:Join()
	w.h:System("Friends"):Join(friend, { line = "mochibun", stuff = "ink", way = "giveBack", start = 1 })
	w.h:Advance(1)
	w.Hold(1)
	w.Hold(2, friend)
	w.Live(2)
	w.h:Call(w.p, "Kites.Stand", { x = 9 })
	w.h:Call(friend, "Kites.Stand", { x = -9 })
	w.Client:Mine() -- the thumb of this side walks there, too
	if w.Client:Hill().mine then
		w.Client:Hill().mine.x = 9
	end
	w.Size(1)
	w.Size(1, friend)
	local met = false
	w.h.kernel.Bus:Subscribe("Kites.Nosed", function()
		met = true
	end)
	for _ = 1, 80 do
		w.Live(0.1)
		if met then
			break
		end
	end
	w.Live(0.2)
	w.Eye(Vector3.new(20, 7, -20), Vector3.new(6, 18, 24), 56)
	w.Shot(if met then "noses" else "NOT MET")
	w.Eye(nil)
	w.Shot("as she sees it")
end
