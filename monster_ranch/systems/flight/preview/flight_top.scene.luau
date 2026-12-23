-- The beads fire, a record, the nests.    python tools/shot.py flight/flight_top --strip 4 --size 1136x640
return function(s)
	local film: any
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
		function(c, h, player)
			film = c.kernel:Get("Flight").Preview(s, c, h, player, { base = 420, crew = { "budling" } })
		end
	)
	film:Until("rocket")
	film:On(0.1, "the last item")
	for _, more in { 0.4, 0.5, 0.5, 0.3 } do
		film:On(more, "rocket")
	end
	film:Until("ladder")
	film:On(0.15, "the nests come")
	film:On(1.2, "1.3 s")
	film:On(2, "3.3 s")
end
