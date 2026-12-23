-- Bullseye, the sum, the player stands again.    python tools/shot.py flight/flight_land --strip 4 --size 1136x640
return function(s)
	local film: any, c: any
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
		function(client, h, player)
			c = client
			film = c.kernel:Get("Flight").Preview(s, c, h, player, { base = 180, crew = { "budling" } })
		end
	)
	film:Until("dive")
	while film:Phase() == "dive" and film.Flight._now().leg.Finish - film.Flight._now().leg.Now > 0.05 do
		film:On(1 / 60)
	end
	c:KeyDown(Enum.KeyCode.Space)
	c:KeyUp(Enum.KeyCode.Space)
	film:Until("down")
	for _, more in { 0.05, 0.12, 0.15, 0.3 } do
		film:On(more, "on the pad")
	end
	film:Until("home")
	film:On(0.3, "home")
	film:On(0.7, "home, 1 s")
	film:On(2, "home, 3 s")
end
