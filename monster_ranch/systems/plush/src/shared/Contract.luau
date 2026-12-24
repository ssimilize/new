--[[
	Plush: everything in Plush Hills has a cord. One takes it in the mouth and walks.
]]
return function(T)
	return {
		Actions = {
			-- Into the mouth: the id of a row of Config.Cords, or "tug" -> { slips = boolean }: too strong for a thread
			Grab = { args = T.struct({ cord = T.string(20, 1) }), rate = 4 },
			Let = { args = T.none, rate = 4 },
			-- At the rope of the sheep: do I walk, or do I stand and hold on
			Lean = { args = T.struct({ walk = T.boolean }), rate = 6 },
			-- Something to eat for the little one in the nest -> {}
			Tend = { args = T.none, rate = 2 },
			-- In the washing machine: I hold on, my finger came down at this time -> { held = 0..7, good = boolean }
			-- And on a sledge: just before a seam of the quilt, it throws me high -> { held = seams so far, good }
			Hold = { args = T.struct({ at = T.optional(T.number()) }), rate = 4 },
		},
		Events = {
			-- { what, ... } to everybody in the land: what has just happened, for eyes and ears. what =
			--   full | slip | home { cord, user? }     curl { user, under? }     kick { user, size, at }     wet { user }     out { user, held, size }
			--   won | lost     giggle | found { user }     sought { users }: hide and seek, whom she has not found
			--   glad | puzzled | hers { user }: a wish in the nest of the mother
			--   sledged { user, hops }: down the quilt to Toon
			--   lift | hug | needle { user, size }     in the lining: in | burst | chin | zip { user }     pocket { n, users }     knot { n, good }
			"Fact",
		},
		Topics = {
			"Pulled", -- player, { cord }: all the way out, once for each pull, for each who pulled
			"Sought", -- player, { kind = "small" | "week", found, stars }: a round of hide and seek is over
			"Lining", -- player, { land }: through the lining and out at her chin
			"Carried", -- player, { by = "bear" | "mobile" | "mother" | "needle" }
			"Sledged", -- player, { size, hops = 0..7 }: down the quilt while she sits up
			"Tug", -- player, { won }
			"Kicked", -- player, { size }
			"Washed", -- player, { held }
		},
		State = { global = true, profile = true, session = true },
	}
end
