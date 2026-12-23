-- What the sky rules do to the picture.    python tools/shot.py flight/flight_rules --strip 3 --size 1136x640
return function(s)
	for _, rule in { "mirror", "planet", "twins", "tide", "night", "thick" } do
		local film: any
		s:Play(
			{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
			function(c, h, player)
				film = c.kernel
					:Get("Flight")
					.Preview(s, c, h, player, { base = 180, rule = rule, crew = { "budling" } })
			end
		)
		film:To(3.2, rule)
		film:To(6.5, rule)
		film:To(8.4, rule)
	end
end
