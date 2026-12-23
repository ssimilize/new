-- A twin presses her paw onto the nest: the fifth print, the eighth, and what all eight call.  python tools/shot.py eggs_stamp --strip 4 --size 568x320
return function(s)
	local film
	s:Play(
		{ systems = { "pets", "worlds", "eggs" }, clients = { "eggs", "pets", "worlds", "world_toon" } },
		function(c, h, player)
			film = c.kernel:Get("Eggs").Preview(s, c, h, player, {
				crew = { { "budling", 12 }, { "bubblin", 30 }, { "staticat", 40 } },
			})
		end
	)
	s.Core.World.Kit:Ready({
		"toon/cradle",
		"toon/cradle_bed",
		"toon/cradle_band",
		"toon/egg_paw",
		"toon/egg_paw_lit",
		"jelly/egg_paw",
		"jelly/egg",
		"jelly/egg_cup",
		"jelly/egg_top",
		"toon/egg",
		"toon/egg_cup",
		"toon/egg_top",
	}, 60)
	s:Step(1)
	local function open(egg: any)
		film:Egg(egg)
		film:Until("love")
	end
	open({ line = "bubblin", size = 1, bullseye = true, prints = 5 })
	film:On(0.2, "her paw flies")
	film:On(0.14)
	film:On(0.05, "splat")
	film:On(0.35, "the fifth print")
	film:On(4)
	open({ line = "staticat", size = 2, bullseye = true, prints = 8 })
	film:On(0.45, "the eighth")
	film:On(0.5, "they light up")
	film:On(0.5, "all eight")
	film:On(5, "a full nest")
	film:Egg({ line = "inklet", size = 2, bullseye = true, called = true })
	film:Until("glow")
	film:On(0.3, "into the egg")
	film:On(0.3, "all of them")
	film:Until("love")
	film:On(1.2, "called")
end
