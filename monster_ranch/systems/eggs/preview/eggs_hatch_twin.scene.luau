-- A twin after a Bullseye: nobody taps, two seconds, she runs into her sister.  python tools/shot.py eggs_hatch_twin --strip 4 --size 1136x640
return function(s)
	local film
	s:Play(
		{ systems = { "pets", "worlds", "eggs" }, clients = { "eggs", "pets", "worlds", "world_toon" } },
		function(c, h, player)
			film = c.kernel:Get("Eggs").Preview(s, c, h, player, {
				crew = { { "budling", 12 }, { "bubblin", 30 }, { "inklet", 60 }, { "staticat", 40 } },
			})
		end
	)
	s.Core.World.Kit:Ready(
		{ "toon/cradle", "jelly/egg", "jelly/egg_cup", "jelly/egg_top", "toon/egg_crack3" },
		40
	)
	s:Step(1)
	film:Egg({ line = "bubblin", size = 3, ending = "roll", bullseye = true, coat = "frost" })
	film:On(0.5, "rolls")
	film:Until("sit")
	film:On(0.3, "bullseye")
	film:Until("glow")
	film:On(0.5, "light")
	film:Until("love")
	film:On(0.2, "a twin")
	film:On(0.6, "runs")
	film:On(0.7, "the cup rolls off")
	film:On(0.7)
	film:On(0.15, "both shine")
	film:On(1.5, "home")
	film:On(6)
	-- Her sister helps from outside.
	film:Egg({ line = "staticat", size = 1, ending = "helper" })
	film:Until("sit")
	film:On(1.6, "her sister comes")
	film:Tap()
	film:On(0.2, "she pecks")
	film:On(0.6)
	film:Tap()
	film:On(0.7, "an eye")
	film:Tap()
	film:Until("love")
	film:On(0.9, "both")
end
