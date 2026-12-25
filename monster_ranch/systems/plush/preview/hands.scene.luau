-- What Plush asks of the hands, on the real ground: a line pulled taut, the flight, the zip, the sheep, the foot, the washing machine, the giggle.
-- python tools/shot.py plush/hands --size 568x320 --scale 1 --strip 4
return function(s)
	local w = require("../../../labs/plush/Setup")(s)
	local C = w.Config
	local row = C.ById.line_spools
	w.size(1)
	w.put(row.x, row.z - 5)
	w.view(0.35, 1)
	s:Shot("a cord on the washing line")
	w.Client:Grab("line_spools")
	w.walk(0, -1, 1.6)
	w.view(0.35, 1)
	s:Shot("taut")
	w.size(0)
	w.walk(0, 0, 0.45)
	s:Shot("turned small on it: she flies")
	w.walk(0, 0, 3)

	w.size(3)
	w.put(C.ById.zip.x + 6, C.ById.zip.z)
	w.Client:Grab("zip")
	w.walk(-1, 0, 2.4)
	w.look({ -150, 190, 260 }, { -160, 30, 0 }, 60)
	s:Shot("a hill at the zip")
	w.Client:Let()

	w.size(2)
	w.put(C.TUG.x + 8, C.TUG.z)
	w.Client:Grab("tug")
	w.walk(1, 0, 1.2)
	w.look({ 140, 20, -404 }, { 136, 8, -452 }, 72)
	s:Shot("a house against twelve sheep")
	w.Client:Let()

	w.size(0)
	w.put(C.TOE.x, C.TOE.z)
	w.view(-1, 0, 12) -- as she sees it, from the free side; the foot is glass for an eye that stands in it
	s:Shot("under the big toe, as she sees it")
	w.look({ 530, 22, -20 }, { 456, 48, -62 }, 78) -- the toe hangs 54 over the grass: from the side one sees both
	s:Shot("the toe over her")
	for i = 1, 60 do
		w.walk(if i % 8 < 4 then 1 else -1, 0, 0.1)
		if w.Mount:Busy(w.player) == "kick" then
			break
		end
	end
	w.walk(0, 0, 1)
	s:Shot("kicked")
	w.walk(0, 0, 4)

	w.size(1)
	local handle = C.ById.washer
	w.put(handle.x, handle.z)
	w.pull("washer", 0, -1)
	w.look({ 260, 60, 270 }, { 190, 50, 420 }, 66)
	s:Shot("the handle of the washing machine")
	w.Client:Let()
	w.put(C.WASH.mouth.x, C.WASH.mouth.z)
	w.walk(0, 0, C.WASH.door + 4)
	s:Shot("round three")
	w.walk(0, 0, 8)
	w.view(0, 1)
	s:Shot("out, and plush")
end
