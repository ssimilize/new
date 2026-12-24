--[[
	Leap: the seesaw as the best way to travel.
]]
return function(T, Content)
	local seams = {}
	for _, seam in Content.Lands.SEAMS do
		seams[seam.id] = true
	end
	return {
		Actions = {
			-- off = milliseconds beside the landing of my monster -> { flight, seconds, to }
			Jump = { args = T.struct({ seam = T.key(seams), off = T.integer(-999, 999) }), rate = 1 },
			Land = { args = T.struct({ flight = T.integer(1, 1e9), stars = T.integer(0, 60) }), rate = 1 },
		},
		Topics = {
			"Leapt", -- player, { seam, to, size }
			"Landed", -- player, { to, stars }
		},
		State = { session = true },
	}
end
