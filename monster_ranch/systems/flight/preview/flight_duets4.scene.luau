-- Finales of two tricks, step by step: the build-up, the punch line, what is left of it.
--   python tools/shot.py flight/flight_duets4 --strip 4 --size 852x480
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
				{ base = 420, crew = { "budling", "inklet" }, world = "toon", seconds = { climb = 40 } }
			)
		end
	)
	film:To(2.5)
	film:Duet("brassling", "cindlet")
	film:Duet("orbiton", "yetikit")
	film:Duet("scarabit", "tinselkit")
	film:Duet("pengling", "inklet")
end
