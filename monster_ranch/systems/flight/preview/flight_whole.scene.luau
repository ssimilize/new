-- The flight with every neighbour that has a client half.
--     python tools/shot.py flight/flight_whole --strip 4 --size 1136x640
return function(s)
	local film: any
	local clients = {}
	for _, id in { "pets", "worlds", "eggs", "flight" } do
		if s.Has == nil or s:Has(id) then
			table.insert(clients, id)
		end
	end
	s:Play({ systems = { "pets", "worlds", "eggs", "flight" }, clients = clients }, function(c, h, player)
		film = c.kernel
			:Get("Flight")
			.Preview(s, c, h, player, { base = 420, sky = false, crew = { "budling", "inklet" } })
	end)
	for _, at in { 0.3, 1.5, 3, 4.1, 4.4, 4.7, 7, 9, 10.7, 10.9, 11, 11.2, 11.4, 13 } do
		film:To(at, string.format("%.1f s", at))
	end
	film:Until("ladder")
	film:On(1, "nests")
	film:Until("dive")
	film:On(1, "dive")
	film:On(3, "dive")
	film:Until("down")
	film:On(0.2, "down")
	film:Until("home")
	film:On(1, "home")
end
