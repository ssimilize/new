-- The missing note: the stage, three heights on it, whoever answers, and the fourth cushion with somebody on it.
-- python tools/shot.py chords/note --size 568x320 --scale 2 --strip 3
return function(s)
	local w = require("./Set")(s, {
		lights = 3,
		hour = 16,
		friends = { { "budling", "ink", 0 }, { "staticat", "ink", 1 }, { "inklet", "ink", 1 } },
	})
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Chords.Note)
	local Friends = w.h:System("Friends")
	w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "missingNote", land = "toon", x = 0, z = 0 })
	w.Until(12, function()
		return w.Row("notes") ~= nil
	end)
	local row = w.Row("notes")
	local ahead = Vector3.new(-math.sin(row.r), 0, -math.cos(row.r))
	local side = Vector3.new(-ahead.Z, 0, ahead.X)
	w.Go(row.x + ahead.X * 34, row.z + ahead.Z * 34, row.r + math.pi)
	w.Ready()
	w.Stand(row.x, row.z)
	w.Look(ahead * 46 + side * 10 + Vector3.new(0, 22, 0), Vector3.new(0, 4, 0), 58)
	s:Shot("four cushions")
	local function seat(n, index, size)
		local x, z = Rules.cushion(row, n)
		w.Go(x, z)
		s:Step(1.2)
		local id = Friends:Team(w.p)[index]
		w.h:Call(w.p, "Friends.Set", { id = id })
		s:Step(1.2)
		w.Big:SetSize(w.p, Friends:Key(w.p, id), size)
	end
	seat(1, 2, 0)
	seat(3, 3, 0)
	local x, z = Rules.cushion(row, 2)
	w.Go(x, z, row.r)
	w.Size(0)
	s:Step(2.4)
	w.Look(ahead * 44 + side * 12 + Vector3.new(0, 20, 0), Vector3.new(0, 4, 0), 58)
	s:Shot("nobody's name")
	for _, one in w.h.kernel.State:GlobalRoot("Friends").out or {} do
		w.Big:SetSize(w.p, one.key, 1)
	end
	for index = 2, 3 do
		w.Big:SetSize(w.p, Friends:Key(w.p, Friends:Team(w.p)[index]), 1)
	end
	w.Until(6, function()
		return row.phase == "answers"
	end)
	s:Step(0.5)
	s:Shot("a chord")
	row.tries = 6
	w.h.kernel.State:DirtyGlobal({ "Chords", "notes" })
	s:Step(0.6)
	s:Shot("and its signs")
	w.Go(row.tx + 9, row.tz)
	s:Step(0.7)
	w.Stand(row.tx, row.tz)
	w.Look(Vector3.new(14, 9, 18), Vector3.new(0, 3, 0), 58)
	s:Shot("whoever has answered")
	local fx, fz = row.tx, row.tz
	for n = 1, 60 do
		if row.phase == "sits" then
			break
		end
		local k = math.min(1, n / 36)
		w.Go(fx + (row.x - fx) * k, fz + (row.z - fz) * k)
		s:Step(0.5)
	end
	s:Step(3)
	w.Stand(row.x, row.z)
	w.Look(ahead * -40 + side * 14 + Vector3.new(0, 17, 0), Vector3.new(0, 4, 0), 56)
	s:Shot("the fourth")
end
