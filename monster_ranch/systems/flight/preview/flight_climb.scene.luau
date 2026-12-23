-- The climb from the bang on.      python tools/shot.py flight/flight_climb --strip 4 --size 1136x640
return function(s)
	local film: any
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
		function(c, h, player)
			film = c.kernel
				:Get("Flight")
				.Preview(s, c, h, player, { base = 260, crew = { "budling", "inklet" } })
		end
	)
	for _, at in { 0.1, 0.3, 0.7, 1.4, 2.5, 3.6, 4.2, 5.1, 6.4, 7.7, 9, 10.3 } do
		film:To(at, string.format("%.1f s", at))
	end
end
