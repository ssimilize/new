-- Home with the egg.    python tools/shot.py flight/flight_dive --strip 4 --size 1136x640
return function(s)
	local film: any
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
		function(c, h, player)
			film = c.kernel:Get("Flight").Preview(s, c, h, player, { base = 420, crew = { "budling" } })
		end
	)
	film:Until("dive")
	film:On(0.15, "the nest swings in")
	for _, more in { 0.35, 0.5, 1, 1.5, 1.5, 1.5 } do
		film:On(more, "dive")
	end
	while film:Phase() == "dive" and film.Flight._now().leg.Finish - film.Flight._now().leg.Now > 1.7 do
		film:On(1 / 60)
	end
	film:On(0.02, "the scarf opens")
	film:On(0.5, "1.2 s to go")
	film:On(0.7, "0.5 s to go")
	film:Until("down")
	film:On(0.05, "down")
end
