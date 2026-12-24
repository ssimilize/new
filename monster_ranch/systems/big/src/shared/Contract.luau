--[[
	Big: how much Big everybody holds and what size everything has now. Shapes of state and API: header of src/server.
]]
return function(T, _Content)
	return {
		Actions = {
			-- The ladder, and the slide on a thing -> { size, free }: with a friend's lights in it the size may stay for now
			Size = { args = T.struct({ key = T.id, size = T.integer(0, 3) }), rate = 6 },
			-- Lights of mine into a friend's hand for 90 seconds -> { free }
			Lend = { args = T.struct({ user = T.userId, n = T.integer(1, 8) }), rate = 2 },
		},
		Topics = {
			"Sized", -- player | nil, { key, size, was }
			"Together", -- player, { key, size, users }: with the lights of several hands it has become this large
			"Pool", -- player, { pool, why }
			"Dizzy", -- owner, { key, left }: it has not lived enough for this size and sinks back in so many seconds
		},
		Cues = {
			"Sized", -- key, size | nil, was | nil: nil = its natural size
			"Refused", -- key, size, why, lacks: it cannot be that size here and now; lacks = so many lights too few, 0 = another reason
			"Tapped", -- size: a silhouette of the ladder, in the same frame
			"Dizzy", -- key, left | false: it cannot hold this size for longer than that; false = over, it sank or it stays
			"Held", -- key | false, at, tall, want: a finger has this thing by the light; want = 0..1 of the way to the next size
		},
		State = { session = true, global = true },
	}
end
