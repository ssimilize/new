-- The eighteen trails as the flyer sees them.    python tools/shot.py flight/flight_trails --strip 6 --size 568x320
return function(s)
	local film: any
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
		function(c, h, player)
			film = c.kernel:Get("Flight").Preview(s, c, h, player, { base = 900, seconds = { climb = 40 } })
		end
	)
	film:To(3)
	for _, trail in s.Content.Trails.List do
		film.Flight._trail(trail.id)
		film:On(0.9, trail.name)
	end
end
