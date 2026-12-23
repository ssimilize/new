-- The four trick shows of this world: baby, teen, mega, then an adult step by step.
--   python tools/shot.py flight/flight_shows_painted --strip 7 --size 852x480
return function(s)
	local film: any
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
		function(c, h, player)
			film = c.kernel:Get("Flight").Preview(
				s,
				c,
				h,
				player,
				{ base = 420, crew = { "budling" }, world = "painted", seconds = { climb = 40 } }
			)
		end
	)
	film:Shows("painted")
end
