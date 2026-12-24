--[[
	Suction Night: a ranch by night. Everything that happens is decided by the server; a player only moves light and bumps into somebody.
]]
return function(T)
	local id = T.string(8, 1) -- of a thing of the field: a slot of home, or l1, l2 .. for what the giant lends; "me" = my hand
	return {
		Actions = {
			-- At the bell of my own ranch: 0 the last night I have won once more, 1 my next one, 2 five further on -> { night }
			Ring = { args = T.struct({ bell = T.integer(0, 2) }), rate = 1 },
			-- At the bell of somebody who is at home: may I defend this home with you? -> { till }
			Knock = { args = T.struct({ user = T.userId }), rate = 1 },
			-- The owner's word; later = not now, but it may ask again (she has the hammer in her hand) -> {}
			Answer = {
				args = T.struct({ user = T.userId, yes = T.boolean, later = T.optional(T.boolean) }),
				rate = 1,
			},
			-- Everything there is to know about a night in sight -> see Server `look`, or { night = false }
			Look = { args = T.struct({ user = T.userId }), rate = 2 },
			-- Pulls a light out of `from` (a thing, or me) into `to`, so that it gets that large -> { ok = true } | { why }
			Draw = {
				args = T.struct({ user = T.userId, from = id, to = id, size = T.integer(0, 3) }),
				rate = 6,
			},
			-- Its light flies home and it is a kitten -> { ok }
			Shrink = { args = T.struct({ user = T.userId, id = id }), rate = 6 },
			-- I ride into one of them, or as a kitten into the machine (who = 0) -> { what = "laugh" | "stop" | false }
			Bump = { args = T.struct({ user = T.userId, who = T.integer(0, 65535) }), rate = 4 },
			-- My own night is over now: nothing is lost by it
			Stop = { args = T.none, rate = 1 },
		},
		Events = {
			-- { user = whose ranch, t, list = news of Play, things = { [id] = { size, lights, coming, awake, by | false, ready } } | nil, hands? }
			"News",
			-- Where they are, five times a second; may get lost (shared/Crowd)
			"Crowd",
			-- To each who was there: { night, won, first, waves, stars, stuffs, laughs, home = name of an owner whose home she has saved for the first time | nil }
			"Dawn",
			"Knocks", -- to the owner: { user, till }: somebody stands at my bell and would like to help
			"Answered", -- to the one who knocked: { user, yes }
			"Calls", -- to a friend who has won enough: { user }: this one has just rung the bell
		},
		Topics = {
			"Rang", -- player, { night }
			"Waved", -- player, { night, stars }: a wave is past and she has moved a light in it
			"Won", -- player, { night, first, owner = user id, new = a home she has never saved before }: for each who was there
			"Laughed", -- player, { kind, trick | false }: rolled down the hill, her light is nearest
		},
		-- global: open = { [u<user>] = { user, site, x, z, night, traits, machine, phase = "table" | "on" | "dawn", wave, of, till, won } }
		-- profile: { best, set, laughs, count, pay = { day, waves }, helped = game day, homes = { [user id] = night }, wall = { { user, night } } }
		-- session: { night = false | user id: whose night I am in }
		State = { global = true, profile = true, session = true },
	}
end
