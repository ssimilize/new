-- The player's own hero in the flight: up, at the top, the egg in her arms, home.
--      python tools/shot.py flight/flight_hero --strip 3 --size 568x320
return function(s)
	local film: any
	s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" },
		clients = { "flight", "eggs", "hero_studio" },
	}, function(c, h, player)
		film = c.kernel:Get("Flight").Preview(s, c, h, player, {
			base = 420,
			nest = false,
			opens = false,
			seconds = { climb = 6 },
			crew = { "budling", "inklet" },
		})
	end)
	film:To(0.4, "0.4 s")
	film:To(2.5, "2.5 s")
	film:Until("gift")
	film:On(1.1, "it comes")
	film:On(0.85, "hers")
	film:Until("dive")
	film:On(1.2, "the dive")
	film:On(1.6, "home")
end
