-- The first time a new floor breaks: silence below it, the world holds its breath, and through.
--   python tools/shot.py flight/flight_first --strip 6 --size 568x320
return function(s)
	local film: any
	s:Play({
		systems = { "pets", "worlds", "eggs", "flight" },
		clients = { "flight", "worlds", "world_toon", "world_jelly" },
	}, function(c, h, player)
		film = c.kernel
			:Get("Flight")
			.Preview(s, c, h, player, { base = 260, sky = false, seconds = { climb = 12 } })
	end)
	local function metres()
		return film.Flight:Now().metres
	end
	local held = false
	while film:Phase() == "climb" and not held do
		film:On(1 / 60)
		held = film.Flight._now().hold > 0
	end
	s:Shot(string.format("held at %d m", metres()))
	for index = 1, 11 do
		film:On(0.16, string.format("+%.2f s, %d m", index * 0.16, metres()))
	end
end
