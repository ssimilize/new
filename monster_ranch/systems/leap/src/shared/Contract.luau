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
			-- off = milliseconds beside the landing of my monster (999 = nobody tapped); aim = where a Hill throws one beyond the next
			-- land -> { flight = Rules.Flight, at }
			Jump = {
				args = T.struct({
					seam = T.key(seams),
					off = T.integer(-999, 999),
					aim = T.optional(T.enum({ "left", "right" })),
				}),
				rate = 1,
			},
			Land = { args = T.struct({ flight = T.integer(1, 1e9), stars = T.integer(0, 60) }), rate = 1 },
		},
		Topics = {
			"Leapt", -- player, { seam, to, size, with = false | userId }
			"Landed", -- player, { to, stars }
		},
		Cues = {
			"Leapt", -- flight: my own, in the frame of the throw
			"Landed", -- { to, stars }
		},
		State = { session = true, profile = true },
	}
end
