-- A new line from the pad into the cradle, three taps, the sneeze.  python tools/shot.py eggs_hatch_new --strip 4 --size 1136x640
return function(s)
	local film
	s:Play(
		{ systems = { "pets", "worlds", "eggs" }, clients = { "eggs", "pets", "worlds", "world_toon" } },
		function(c, h, player)
			film = c.kernel:Get("Eggs").Preview(s, c, h, player, {
				crew = { { "budling", 12 }, { "bubblin", 30 }, { "inklet", 60 } },
			})
		end
	)
	s.Core.World.Kit:Ready(
		{ "toon/cradle", "toon/egg", "toon/egg_cup", "toon/egg_top", "toon/egg_crack3" },
		40
	)
	s:Step(1)
	film:Egg({ line = "staticat", size = 2, ending = "hat" })
	film:On(0.35, "rolls")
	film:On(0.45, "bounces")
	film:Until("sit")
	film:On(0.5, "lies there")
	film:On(1.2)
	film:Tap()
	film:On(0.15, "first tap")
	film:On(0.6)
	film:Tap()
	film:On(0.25, "second tap: an eye")
	film:On(0.7)
	film:Tap()
	film:On(0.3, "third tap: the colour")
	film:On(0.6, "just before")
	film:Until("love")
	film:On(0.06, "open")
	film:On(0.25, "jumps")
	film:On(0.7, "lands")
	film:On(0.9, "hat")
	film:On(1.4, "sneezed and fell")
	film:On(1.4, "sees you")
	film:On(1.45, "into the book")
	film:On(1.5, "home again")
end
