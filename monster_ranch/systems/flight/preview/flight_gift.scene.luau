-- No nests to choose from: silence at the top, and the one egg floats down into the arms.
--   python tools/shot.py flight/flight_gift --strip 4 --size 568x320
return function(s)
	local film: any
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight", "eggs" } },
		function(c, h, player)
			film = c.kernel
				:Get("Flight")
				.Preview(s, c, h, player, { base = 420, nest = false, opens = false, seconds = { climb = 6 } })
		end
	)
	film:Until("gift")
	film:On(0.3, "0.3 s")
	film:On(0.4, "0.7 s")
	film:On(0.4, "1.1 s")
	film:On(0.4, "1.5 s")
	film:On(0.35, "1.85 s: hers")
	film:On(0.5, "2.35 s")
	film:Until("dive")
	film:On(0.3, "the dive")
	film:On(0.9, "1.2 s later")
end
