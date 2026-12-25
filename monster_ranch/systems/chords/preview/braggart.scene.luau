-- The braggart: on its molehill, from her saddle, in its ring, and after it has won.
-- python tools/shot.py chords/braggart --size 568x320 --scale 2 --strip 3
return function(s)
	local w = require("../tests/Set")(s, { lights = 3, hour = 10, server = { "ring" }, client = { "ring" } })
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Chords.Braggart)
	w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "braggart", land = "toon", x = 0, z = 0 })
	w.Until(12, function()
		return w.Row("shows") ~= nil
	end)
	local row, id = w.Row("shows")
	local r = w.h:System("Wild"):Get(row.key).r
	local fx, fz = -math.sin(r), -math.cos(r)
	w.Go(row.x + fx * 13, row.z + fz * 13, r + math.pi)
	w.Ready()
	w.Stand(row.x, row.z)
	w.Look(Vector3.new(fx * 11 + fz * 5, 5.5, fz * 11 - fx * 5), Vector3.new(0, 3, 0), 50)
	w.Until(15, function() -- its body comes when it is in the picture
		return w.c.kernel:Get("Wild"):Body(row.key) ~= nil
	end)
	s:Step(0.5)
	w.Shot("a kitten with a sash")
	w.Look(Vector3.new(fx * 26 + fz * 7, 13, fz * 26 - fx * 7), Vector3.new(0, 4, 0), 62)
	s:Step(0.4)
	w.Shot("from the saddle")
	w.h:Call(w.p, "Chords.Dare", { id = id })
	s:Step(3)
	local Ring = w.c.kernel:Get("Ring")
	local beat, shown = 0, 0
	w.Until(60, function()
		local fight = Ring:Fight()
		if fight and fight.beat > beat and fight.foe.turn == fight.beat then
			beat = fight.beat
			w.h:Invoke(w.p, "Ring.Answer", {
				fight = fight.id,
				beat = beat,
				size = Rules.loses(fight.foe.body, 2),
			})
			if shown < 2 then
				shown += 1
				s:Step(0.3)
				w.Shot("its ring " .. shown)
			end
		end
		return row.mood == "won"
	end)
	s:Step(1)
	w.Look(Vector3.new(fx * 13 + fz * 6, 6.5, fz * 13 - fx * 6), Vector3.new(0, 4, 0), 54)
	s:Step(0.4)
	w.Shot("it has won")
end
