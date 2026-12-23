-- How hazards come: a lump falls onto its print, yarn rolls across, the wall throws into stars.
--     python tools/shot.py flight/flight_comes --strip 4 --size 568x320
return function(s)
	local film: any
	s:Play({
		systems = { "pets", "worlds", "eggs", "flight" },
		clients = { "flight", "worlds", "world_toon", "world_jelly", "world_clay", "world_plush" },
	}, function(c, h, player)
		film = c.kernel
			:Get("Flight")
			.Preview(s, c, h, player, { base = 1500, seed = 12, seconds = { climb = 26 } })
	end)
	local function free(at: number): boolean -- no floor near
		for _, hole in film.Flight._now().holes do
			if hole > at - 2 and hole < at + 0.4 then
				return false
			end
		end
		return true
	end
	local shown = {}
	for _, item in film.Flight._now().leg.Course.items do
		local kind = item.hazard
		if kind and free(item.t) and (shown[kind] or 0) < 2 and item.t > film.Flight._now().leg.Now + 1.3 then
			shown[kind] = (shown[kind] or 0) + 1
			for _, before in { 1.2, 0.8, 0.5, 0.25 } do
				while film.Flight._now().leg.Now < item.t - before do -- a new world holds the course
					film:On(1 / 60)
				end
				s:Shot(string.format("%s %.2f", kind, before))
			end
		end
	end
end
