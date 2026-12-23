-- A legendary line: silence, then the whole sky.  python tools/shot.py eggs_legendary --strip 4 --size 1136x640
return function(s)
	local film
	s:Play(
		{ systems = { "pets", "worlds", "eggs" }, clients = { "eggs", "pets", "worlds", "world_toon" } },
		function(c, h, player)
			film = c.kernel
				:Get("Eggs")
				.Preview(s, c, h, player, { crew = { { "budling", 12 }, { "bubblin", 30 } } })
		end
	)
	local Lines = s.Content.Lines
	local Kit = s.Core.World.Kit
	Kit:Ready({
		"toon/cradle",
		"moon/egg",
		"moon/egg_cup",
		"moon/egg_top",
		"foil/egg",
		"foil/egg_cup",
		"foil/egg_top",
	}, 40)
	Kit:Ready(
		{ "toon/egg_crack1", "toon/egg_crack2", "toon/egg_crack3", "toon/egg_rays", "toon/egg_aurora" },
		40
	)
	s:Step(1)
	film:Egg({ line = Lines.ByWorld.moon[4].id, size = 4, ending = "upside", coat = "aurora" })
	film:Until("sit")
	film:On(1, "the moon in the straw")
	film:Tap()
	film:On(0.7)
	film:Tap()
	film:On(0.7)
	film:Tap()
	film:On(0.2, "gold")
	film:On(0.45, "silence")
	film:On(0.3, "upside down")
	film:Until("love")
	film:On(0.05, "now")
	film:On(0.3, "the whole sky")
	film:On(0.6, "there she is")
	film:On(2, "she")
	film:On(3.2, "home")
	-- A rare one darkens the picture.
	film:Egg({ line = Lines.ByWorld.foil[3].id, size = 3, ending = "back" })
	film:Until("sit")
	for _ = 1, 3 do
		film:On(0.4)
		film:Tap()
	end
	film:On(0.8, "rare: dark")
	film:Until("love")
	film:On(0.15, "rare")
	film:On(2.2, "sneezed")
	film:On(0.7, "back in the shell")
	film:On(1.7, "over the edge")
end
