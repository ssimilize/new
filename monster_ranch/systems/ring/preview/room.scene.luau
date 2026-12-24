-- What grows between the two hops aside: the same meadow before, on the way, and with room.
--   python tools/line.py ring + shot ring/room --size 568x320 --scale 1 --strip 4
return function(s)
	local f = require("../tools/Fight").open(
		s,
		{ mine = "staticat", lights = 4, wild = { line = "budling", size = 2 } }
	)
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	local show = f.ring:Show()
	local room = show.stand.room
	local count, laid = 0, 0
	for _, one in room.aside do
		count += 1
		if one.u > 0 or one.t > 0 then
			laid += 1
		end
	end
	print("things aside", count, "on the way", laid)
	s:Shot("a")
	f:Play(0.5, 0.25)
	f:Play(1, 1)
end
