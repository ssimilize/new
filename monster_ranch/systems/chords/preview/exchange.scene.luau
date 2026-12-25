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
	w.Look(ahead * 17 + side * 6 + Vector3.new(0, 13, 0), Vector3.new(0, 3, 0), 56)
	s:Step(1)
	w.Shot("five and a suitcase")
	local function near()
		w.Go(row.x + ahead.X * 9 - side.X * 7, row.z + ahead.Z * 9 - side.Z * 7, row.r + math.pi)
	end
	near()
	s:Step(1.2)
	local id = Friends:Team(w.p)[2]
	w.h:Call(w.p, "Friends.Set", { id = id })
	s:Step(1.2)
	print(`the sign says {row.size}, she can: {w.Big:SetSize(w.p, Friends:Key(w.p, id), row.size)}`)
	near()
	s:Step(1)
	w.Shot("yours for a day")
	w.Until(12, function()
		return w.Row("guests") ~= nil
	end)
	print(`the guest comes along: {w.Row("guests") ~= nil}`)
	s:Step(0.8)
	w.Look(ahead * 23 + side * 11 + Vector3.new(0, 15, 0), ahead * 7 + Vector3.new(0, 3, 0), 58)
	w.Shot("swapped")
	w.h.kernel.Bus:Publish("Tasks.Done", w.p, { kind = "race" })
	local at = w.Mount:Where(w.p)
	w.Go(at.x + ahead.X * 30, at.z + ahead.Z * 30, row.r)
	-- The guest and its suitcase, wherever it is just now, and she behind it.
	local function guest(label)
		local row = w.Row("guests")
		local one = row and w.h:System("Wild"):Get(row.key)
		if one then
			local here = w.Mount:Where(w.p)
			local way = Vector3.new(one.x - here.x, 0, one.z - here.z)
			way = if way.Magnitude > 1 then way.Unit else ahead
			w.Stand(one.x, one.z)
			w.Look(
				way * 13 + Vector3.new(way.Z, 0, -way.X) * 7 + Vector3.new(0, 9, 0),
				Vector3.new(0, 2.5, 0),
				54
			)
			w.Until(8, function()
				return w.c.kernel:Get("Wild"):Body(row.key) ~= nil
			end)
			s:Step(0.3)
		end
		w.Shot(label)
	end
	s:Step(4)
	guest("it comes along")
	w.h.kernel.Bus:Publish("Leap.Landed", w.p, { to = "plush" })
	s:Step(2.6)
	w.h.kernel.Bus:Publish("Clouds.Made", w.p, { coat = "golden" })
	s:Step(0.4)
	guest("the third thing")
	w.Until(12, function()
		return w.Row("guests") == nil
	end)
	at = w.Mount:Where(w.p)
	w.Stand(at.x, at.z)
	w.Look(ahead * 9 + side * 5 + Vector3.new(0, 7, 0), Vector3.new(0, 2.5, 0), 54)
	s:Step(0.8)
	w.Shot("it stays")
end
