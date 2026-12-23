--!native
-- Spark Gloves: without fingers, a thick band at the wrist, a stud on the back of the hand.
return {
	id = "spark",
	slot = "gloves",
	name = "Spark Gloves",
	set = "stormstar",
	tier = 1,
	channels = { "second", "accent" },
	make = function(w, look)
		local c = w.colours
		look.body = look.body or {}
		look.body.glove = c.second
		local wrist = -w.M.upper - w.M.fore
		local band = w.Loft.ring(
			{ y = wrist - 0.02, wide = 0.17, high = 0.12, thick = 0.05 },
			{ sides = 20, colour = c.accent }
		)
		w:Put(band, { name = "wrist", on = "arm", bind = "limb", line = 0.018 })
	end,
}
