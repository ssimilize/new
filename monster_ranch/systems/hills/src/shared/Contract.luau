--[[
	Hills: every 20 minutes one of the old ones wakes, for the whole server.
]]
return function(T, Content)
	return {
		Actions = {
			-- I scratch where it itches: spot 1..4 of the row
			Itch = { args = T.struct({ spot = T.integer(1, 4) }), rate = 2 },
			-- I have held for so long since the last call, milliseconds
			Pull = { args = T.struct({ ms = T.integer(1, 1000) }), rate = 2 },
			-- With its chord, alone or with friends
			Call = { args = T.struct({ land = T.key(Content.Lands.ById) }), rate = 0.2 },
			-- The cord of a land, my hand is on it and lights the threads of the hearts I have -> { at } all ten are lit, its wonder begins then; { rest } not yet, or the land cannot before then: my hand stays there, nothing is used up until it goes
			Cord = { args = T.struct({ land = T.key(Content.Lands.ById) }), rate = 0.5 },
			-- Through the door of the Hollow, down or up again: who stands before it -> { inside = boolean }
			Enter = { args = T.none, rate = 1 },
			-- As a kitten, beside one of the shy ones down there
			Shy = { args = T.struct({ n = T.integer(1, 2) }), rate = 1 },
			-- What goes after me now and comes out with me: a drawing in Blot's Hollow, a clean cloud in Mizzle's, a bun in Granny Bun's, who has hatched in Uncle Floe's, a weather in Aunt Pancake's, the dark in Lamplight's
			Draw = {
				args = T.struct({
					kind = T.key({
						chick = true,
						bunny = true,
						whale = true,
						worm = true,
						lamb1 = true,
						lamb2 = true,
						lamb3 = true,
						lamb4 = true,
						lamb5 = true,
						bun = true,
						sun = true,
						rain = true,
						snow = true,
						storm = true,
						wind = true,
						shade = true,
						hatch1 = true,
						hatch2 = true,
						hatch3 = true,
						hatch4 = true,
						hatch5 = true,
						hatch6 = true,
					}),
				}),
				rate = 1,
			},
		},
		Events = {
			-- { what, user?, spot?, size?, x?, z? }: what Event.step says has happened, for everybody's eyes and ears
			"Fact",
			-- { key, share, stars, cub }: for each who has helped
			"Thanks",
		},
		Topics = {
			"Woke", -- nil, { key, land, line, called }
			"Up", -- nil, { key, land, called }: phase 2 begins, it gets up and runs; home and walk hear it
			"Popped", -- nil, { key, size }
			"Over", -- player, { key, land, share }: once for everybody who helped; share = his part, 0 to 1
			"Wonder", -- nil, { land, at, till, by? }: by = true: its cord has been pulled, then the list of users whose it is; told minutes before the wonder of that land begins (content/Wonders)
			"Round", -- nil, { land, key, at, till }: at sunset the friend Hill of the land goes its round (shared/Round)
			"WonderSeen", -- player, { land, first }: once a week for each
		},
		State = { global = true, profile = true, session = true },
	}
end
