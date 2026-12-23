-- Ten rings in a row, and what is in the way.    python tools/shot.py flight/flight_fever --strip 4 --size 1136x640
return function(s)
	local film: any
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
		function(c, h, player)
			film = c.kernel
				:Get("Flight")
				.Preview(s, c, h, player, { base = 420, full = true, chain = 5, crew = { "budling" } })
		end
	)
	local tries = 0
	while film:Phase() == "climb" and not film.Flight._now().hot and tries < 900 do
		film:On(1 / 60)
		tries += 1
	end
	film:On(0.05, "Fever")
	film:On(0.2, "0.2 s later")
	film:On(0.5, "0.7 s")
	film:On(1, "1.7 s")
	film:On(2, "3.7 s")
	film.Still = true
	for _ = 1, 3 do
		film:On(1.2, "hands off")
	end
end
