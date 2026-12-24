-- Hide and seek: her whisker, her eyes, the light on the quilt, a horse that passes for a tree, and one who does not.
-- python tools/shot.py plush/seek --size 568x320 --scale 1 --strip 3
return function(s)
	local w = require("../../../labs/plush/Setup")(s)
	local C = w.Config
	w.size(1)
	w.put(C.ById.whisker.x, C.ById.whisker.z)
	w.look({ -350, 40, -60 }, { -500, 50, 0 }, 70)
	s:Shot("her whisker")
	w.Client:Grab("whisker")
	for _ = 1, 60 do -- until she has it
		w.walk(1, 0, 0.1)
		if w.h:Client(w.player).global.Plush.seek then
			break
		end
	end
	assert(w.h:Client(w.player).global.Plush.seek, "the whisker woke nobody")
	w.Client:Let()
	w.look({ -250, 90, 60 }, { -530, 60, 0 }, 60)
	s:Shot("she counts")
	w.put(-362, -140)
	w.walk(0, 0, C.SEEK.rounds.small[2] + 2.5)
	w.look({ -200, 130, 40 }, { -500, 50, -20 }, 64)
	s:Shot("she seeks")
	w.walk(0, 0, 3)
	w.view(-1, 0.1)
	s:Shot("beside a tree")
	w.put(-280, 20)
	for i = 1, 200 do
		w.walk(if i % 8 < 4 then 1 else -1, 0, 0.1)
		local seek = w.h:Client(w.player).global.Plush.seek
		if not seek or seek.found["u" .. w.player.UserId] then
			break
		end
	end
	w.view(-1, 0)
	s:Shot("found on the meadow")
end
