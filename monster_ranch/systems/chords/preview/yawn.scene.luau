-- The yawn that arrives: the sleepers at night, the bubble on its way, she takes it, and the one that never sleeps.
-- python tools/shot.py chords/yawn --size 568x320 --scale 2 --strip 3
return function(s)
	local w = require("./Set")(s, { lights = 1, hour = 21 })
	local Chords = w.Chords
	w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "yawn", land = "toon", x = 0, z = 0 })
	w.Until(12, function()
		return w.Row("yawns") ~= nil
	end)
	local row = w.Row("yawns")
	local _ = Chords
	local a, b = row.links[2], row.links[3]
	local mx, mz = (a.x + b.x) / 2, (a.z + b.z) / 2
	local dx, dz = (b.x - a.x), (b.z - a.z)
	local long = math.sqrt(dx * dx + dz * dz)
	dx, dz = dx / long, dz / long
	w.Go(mx, mz, math.atan2(-dx, -dz))
	w.Size(1)
	w.Ready()
	w.Stand(row.links[1].x, row.links[1].z)
	local side = Vector3.new(-dz, 0, dx)
	w.Until(20, function()
		return w.Row("yawns").phase == "yawn"
	end)
	s:Step(1.4)
	w.Look(side * 34 + Vector3.new(0, 14, 0), Vector3.new(dx * 14, 5, dz * 14), 60)
	w.Shot("the first one yawns")
	w.Until(12, function()
		return w.Row("yawns").phase == "drift"
	end)
	s:Step(0.6)
	w.Shot("it drifts")
	w.Until(20, function()
		local now = w.Row("yawns")
		return now.phase == "yawn" and now.from.user ~= nil and now.from.user ~= false
	end)
	s:Step(1.5)
	w.Stand(mx, mz)
	w.Look(side * 26 + Vector3.new(-dx * 6, 11, -dz * 6), Vector3.new(0, 6, 0), 62)
	w.Shot("she has it")
	w.Until(12, function()
		return w.Row("yawns").phase == "drift"
	end)
	s:Step(0.7)
	w.Look(side * 40 + Vector3.new(0, 16, 0), Vector3.new(dx * 12, 6, dz * 12), 60)
	w.Shot("and hands it on")
	local goal = row.goal
	w.Go((b.x + goal.x) / 2, (b.z + goal.z) / 2)
	w.Until(60, function()
		local now = w.Row("yawns")
		return now == nil or now.phase == "drift" and now.to.key == now.goal.key
	end)
	w.Stand(goal.x, goal.z)
	w.Look(Vector3.new(-dx * 17, 7, -dz * 17) + side * 6, Vector3.new(0, 4, 0), 60)
	s:Step(0.8)
	w.Shot("the one that never sleeps")
	w.Until(12, function()
		local now = w.Row("yawns")
		return now == nil or now.phase == "done"
	end)
	s:Step(1)
	w.Shot("does")
end
