--[[
	Dreams: three sleepers make a dungeon: place, trouble, wish. Everything in it comes from its seed.
]]
return function(T, _Content)
	local dream = T.id
	return {
		Actions = {
			-- Who falls asleep: the first brings the place, the second the trouble, the third the wish -> { dream }
			-- week = true on my own ranch: the dream of the week, if my team can ride it, else my own
			Begin = {
				args = T.struct({ ids = T.array(T.id, 3, 1), week = T.optional(T.boolean) }),
				rate = 0.5,
			},
			-- How deep my friends got in the dream of the week -> { lamps = { { user, depth } }, the deepest first }
			Lamps = { args = T.none, rate = 0.5 },
			-- Into a friend's dream
			Enter = { args = T.struct({ dream = dream }), rate = 1 },
			-- Through a door to the next floor; door = its size. After the last floor it wakes everybody
			Reach = {
				args = T.struct({ dream = dream, floor = T.integer(2, 999), door = T.integer(0, 3) }),
				rate = 2,
			},
			-- A sleeper lends its power for three seconds
			Call = { args = T.struct({ dream = dream, id = T.id }), rate = 1 },
			Wake = { args = T.none, rate = 1 },
		},
		Events = {
			"Act", -- { what, room?, user?, size? }: struck, woken, won, lost, found, wish: something the trouble, a room or the wish did
			"Morning", -- { floors, wish = came true?, stars, gift = false | id, depth, record, week = was it the dream of the week? }: what one takes home
		},
		Topics = {
			"Began", -- player, { dream, place, trouble, wish }
			"Floor", -- player, { dream, floor }
			"Woke", -- player, { dream, floors, wish = came true? }
		},
		Cues = {
			"Opened", -- { floor, place }: a floor lies before me
			"Closed", -- I am awake
		},
		State = { profile = true, global = true, session = true },
	}
end
