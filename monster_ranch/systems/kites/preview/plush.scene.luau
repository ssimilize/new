-- The hill on the belly in Plush in the morning.  python tools/shot.py kites/plush --size 1136x640
return function(s)
	local w = require("./Set")(s, { hill = "plush", line = "mochibun", hour = 9, seed = 5 })
	w.Hold(1)
	w.Live(30, "good")
	w.Shot("as she sees it")
	w.Eye(Vector3.new(-34, 9, -34), Vector3.new(6, 15, 20), 62)
	w.Shot("the hill")
	w.Eye(Vector3.new(16, 5, -17), Vector3.new(-1, 15, 18), 60)
	w.Shot("she and her rope")
end
