-- The tower with the sheep awake, the bear with a horse in his arms, the crane, and what is under the bed.
-- python tools/shot.py plush/pals --size 568x320 --scale 1 --strip 3
return function(s)
	local w = require("../../../labs/plush/Setup")(s)
	local C = w.Config
	local Pals = require(s.game:GetService("ReplicatedStorage").Systems.Plush.Pals)
	w.size(1)
	w.put(C.SHEEP.x - 150, C.SHEEP.z + 170)
	for _ = 1, 300 do
		local phase, share = Pals.sheep(w.h.adapters.Clock.Unix())
		if phase == "shakes" and share > 0.4 then
			break
		end
		w.walk(0, 0, 0.1)
	end
	w.look({ 120, 120, -160 }, { 330, 170, -380 }, 66)
	s:Shot("the sheep shakes herself")
	w.put(C.HUG.x, C.HUG.z)
	w.walk(0, 0, 3.6)
	w.look({ 260, 90, 230 }, { 410, 80, 360 }, 66)
	s:Shot("the bear hugs")
	w.walk(0, 0, 5)
	w.beside(-60, -50, 26)
	s:Shot("on his head")
	w.put(C.LIFT.x + 4, C.LIFT.z)
	w.Client:Grab("mobile")
	w.walk(0, 1, 1.4)
	w.Client:Let()
	w.put(C.LIFT.x + 4, C.LIFT.z)
	w.walk(0, 0, 3)
	s:Shot("round with the mobile")
	w.walk(0, 0, 6)
	w.beside(40, 60, 26)
	s:Shot("on the cloud")
	w.size(0)
	w.put(C.ById.star.x, C.ById.star.z)
	w.look({ -470, 40, -460 }, { -560, 45, -566 }, 70)
	s:Shot("something large in the dark")
	w.Client:Grab("star")
	w.walk(1, 0, 1)
	w.Client:Let()
	w.walk(0, 0, 0.6)
	w.look({ -470, 40, -460 }, { -560, 45, -566 }, 70)
	s:Shot("it is one rabbit")
end
