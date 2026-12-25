-- The exchange student: the camp, hers beside the fire, the guest with its suitcase, and what it has seen.
-- python tools/shot.py chords/exchange --size 568x320 --scale 2 --strip 3
return function(s)
	local w = require("../tests/Set")(s, {
		lights = 3,
		hour = 18.4,
		friends = { { "budling", "ink", 1 }, { "staticat", "ink", 1 } },
	})
	local Friends = w.h:System("Friends")
	w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "exchange", land = "toon", x = 0, z = 0 })
	w.Until(12, function()
		return w.Row("camps") ~= nil
	end)
	local row = w.Row("camps")
	local ahead = Vector3.new(-math.sin(row.r), 0, -math.cos(row.r))
	local side = Vector3.new(-ahead.Z, 0, ahead.X)
	w.Go(row.x + ahead.X * 30, row.z + ahead.Z * 30, row.r + math.pi)
	w.Ready()
	w.Stand(row.x, row.z)
	w.Look(ahead * 21 + side * 8 + Vector3.new(0, 17, 0), Vector3.new(0, 3, 0), 58)
	s:Step(1)
	w.Shot("five and a suitcase")
	w.Go(row.x + ahead.X * 13 + side.X * 4, row.z + ahead.Z * 13 + side.Z * 4, row.r + math.pi)
	s:Step(1.2)
	local id = Friends:Team(w.p)[2]
	w.h:Call(w.p, "Friends.Set", { id = id })
	s:Step(1.2)
	w.Big:SetSize(w.p, Friends:Key(w.p, id), row.size)
	s:Step(1.4)
	w.Shot("yours for a day")
	s:Step(3)
	w.Look(ahead * 23 + side * 11 + Vector3.new(0, 15, 0), ahead * 7 + Vector3.new(0, 3, 0), 58)
	w.Shot("swapped")
	w.h.kernel.Bus:Publish("Tasks.Done", w.p, { kind = "race" })
	local at = w.Mount:Where(w.p)
	w.Go(at.x + ahead.X * 30, at.z + ahead.Z * 30, row.r)
	s:Step(3)
	at = w.Mount:Where(w.p)
	w.Stand(at.x, at.z)
	w.Look(ahead * 11 + side * 9 + Vector3.new(0, 12, 0), ahead * -3 + Vector3.new(0, 4, 0), 58)
	w.Shot("it comes along")
	w.h.kernel.Bus:Publish("Leap.Landed", w.p, { to = "plush" })
	s:Step(2.6)
	w.h.kernel.Bus:Publish("Clouds.Made", w.p, { coat = "golden" })
	s:Step(0.7)
	w.Shot("the third thing")
	s:Step(4)
	w.Shot("it stays")
end
