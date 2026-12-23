-- The fever of each of the nine worlds: the burst, and what keeps pouring.
--     python tools/shot.py flight/flight_fevers --strip 6 --size 568x320
return function(s)
	for _, world in s.Content.Worlds.List do
		local film: any
		s:Play(
			{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
			function(c, h, player)
				film = c.kernel:Get("Flight").Preview(
					s,
					c,
					h,
					player,
					{ base = 420, full = true, chain = 9, world = world.id, sky = false }
				)
			end
		)
		local tries = 0
		while film:Phase() == "climb" and not film.Flight._now().hot and tries < 900 do
			film:On(1 / 60)
			tries += 1
		end
		film:On(0.16, world.name)
		film:On(1, "1.2 s")
	end
end
