-- Nobody is left whom the prints could call: all eight jump into the egg, and the weather they bring runs over it.
-- python tools/shot.py eggs_gift --strip 4 --size 568x320
return function(s)
	local film
	s:Play(
		{ systems = { "pets", "worlds", "eggs" }, clients = { "eggs", "pets", "worlds", "world_toon" } },
		function(c, h, player)
			film = c.kernel:Get("Eggs").Preview(s, c, h, player, {
				crew = { { "budling", 12 }, { "inklet", 30 }, { "staticat", 40 } },
			})
		end
	)
	s.Core.World.Kit:Ready({
		"toon/cradle",
		"toon/cradle_bed",
		"toon/cradle_band",
		"toon/egg_paw",
		"toon/egg_paw_lit",
		"toon/egg",
		"toon/egg_cup",
		"toon/egg_top",
		"toon/egg_candy",
	}, 60)
	s:Step(1)
	film:Egg({ line = "staticat", size = 2, bullseye = true, prints = 1, gift = true, coat = "candy" })
	film:Until("glow")
	film:On(0.05, "eight prints")
	film:On(0.3, "into the egg")
	film:On(0.2, "a coat")
	film:On(0.3, "all over it")
	film:Until("love")
	film:On(0.3, "out")
	film:On(0.8, "her own print")
	film:On(1.2, "she wears it")
end
