--[[
	Hills: every 20 minutes one of the old ones wakes, for the whole server.
]]
return function(T, Content)
	return {
		Actions = {
			-- I scratch where it itches: ear 1, back 2, belly 3, paw 4
			Itch = { args = T.struct({ spot = T.integer(1, 4) }), rate = 2 },
			-- I have held for so long since the last call, milliseconds
			Pull = { args = T.struct({ ms = T.integer(1, 1000) }), rate = 2 },
			-- With its chord, alone or with friends
			Call = { args = T.struct({ land = T.key(Content.Lands.ById) }), rate = 0.2 },
			-- Down into the Hollow
			Enter = { args = T.none, rate = 1 },
		},
		Topics = {
			"Woke", -- nil, { key, land, line }
			"Popped", -- nil, { key, size }
			"Over", -- player, { key, land, share }: once for everybody who helped; share = his part, 0 to 1
		},
		State = { global = true },
	}
end
