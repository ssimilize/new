--[[
	Season: a road of looks. What each payload means: README.md beside this folder.
]]
return function(T, Content)
	return {
		Actions = {
			-- What lies at a stop: side "free" or "more" -> { id }. Asked twice it gives once
			Take = {
				args = T.struct({
					season = T.key(Content.Seasons.ById),
					stop = T.integer(1, 20),
					side = T.key({ free = true, more = true }),
				}),
				rate = 5,
			},
			-- Another road from now on -> { season }
			Walk = { args = T.struct({ season = T.key(Content.Seasons.ById) }), rate = 3 },
		},
		Events = {
			"Reached", -- { season, stop }: a stop was reached, its thing can be taken
			"Opened", -- { season }: the second side is hers
		},
		Topics = {
			"Reached", -- { season, stop }
		},
		State = { profile = true, session = true },
	}
end
