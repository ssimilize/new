-- All twelve tricks, two pictures each.    python tools/shot.py flight/flight_tricks --strip 6 --size 1136x640
-- The second row has eaten well, the third are giants.
return function(s)
	local Lines = s.Content.Lines
	local film: any
	local names = {
		"bolt",
		"updraft",
		"copy",
		"comet",
		"bubble",
		"float",
		"blackhole",
		"slam",
		"lasso",
		"cloud",
		"bloom",
		"echo",
	}
	local by = {}
	for _, line in Lines.List do
		by[line.trick] = by[line.trick] or line.id
	end
	for from = 1, #names, 3 do
		local crew = { by[names[from]], by[names[from + 1]], by[names[from + 2]] }
		s:Play(
			{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
			function(c, h, player)
				film = c.kernel:Get("Flight").Preview(s, c, h, player, {
					base = 420,
					crew = crew,
					eaten = if from == 7 then 1e9 elseif from == 4 then 1e5 else nil,
				})
			end
		)
		film:To(3)
		for slot = 1, 3 do
			film.Flight._trick(slot)
			film:On(0.5, names[from + slot - 1])
			film:On(0.8, names[from + slot - 1] .. ", 1.3 s")
			film:On(1.8)
		end
	end
end
