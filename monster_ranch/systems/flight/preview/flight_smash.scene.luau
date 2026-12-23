-- Six ways through a floor, each just before, in and just after it.
--     python tools/shot.py flight/flight_smash --strip 6 --size 568x320
return function(s)
	local film: any
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
		function(c, h, player)
			film = c.kernel
				:Get("Flight")
				.Preview(s, c, h, player, { base = 2e6, sky = false, seconds = { climb = 40 } })
		end
	)
	local holes = film.Flight._now().holes
	for _, at in holes do
		film:To(at - 0.28)
		local way = film.Flight._now().smash.Way
		s:Shot(way .. ", before")
		film:To(at + 0.18, way .. ", in it")
		film:To(at + 0.52, "after")
		if at == holes[6] then
			break
		end
	end
end
