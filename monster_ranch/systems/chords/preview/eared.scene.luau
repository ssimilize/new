-- The cloud with two ears, wrung out by a wall of teddies: the puddle, somebody in it, and its new coat.
-- python tools/shot.py chords/eared --size 568x320 --scale 2 --strip 3
return function(s)
	local w =
		require("../tests/Set")(s, { lights = 8, hour = 10, server = { "clouds" }, client = { "clouds" } })
	w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "earedCloud", land = "toon", x = 0, z = 0 })
	w.Go(100, 192, 0) -- behind the puddle: the camera looks from the other side
	w.Size(2)
	w.Ready()
	w.Stand(100, 165)
	w.h.kernel.Bus:Publish("Clouds.Soaked", w.p, {
		land = "toon",
		id = "toon_1",
		coat = "golden",
		x = 100,
		z = 165,
		by = { w.p.UserId },
		under = { w.p.UserId },
	})
	w.Until(6, function()
		return w.Row("soaked") ~= nil
	end)
	s:Step(0.7)
	w.Look(Vector3.new(14, 14, -20), Vector3.new(0, 4, 0), 60)
	w.Shot("a puddle")
	s:Step(1)
	w.Look(Vector3.new(7, 6, -10), Vector3.new(0, 2.5, 0), 52)
	w.Shot("somebody is in it")
	s:Step(1.2)
	w.Shot("soaked")
	w.Until(8, function()
		return w.Row("soaked") == nil
	end)
	s:Step(0.6)
	w.Look(Vector3.new(16, 14, -20), Vector3.new(0, 6, 6), 60)
	w.Shot("into her paws")
end
