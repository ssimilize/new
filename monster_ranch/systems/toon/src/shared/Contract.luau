--[[
	Toon: the toys of Toon Meadows. What one feels is on the own phone; here is only what others see, too, and what is paid.
]]
return function(T)
	return {
		Actions = {
			-- At the hat cannon. shot = false: I am in it (-> { ok }), the server lends me the speed; true: off I go
			Cannon = { args = T.struct({ shot = T.boolean }), rate = 2 },
			-- At the balloon post: a balloon more (-> { ok, held = how many I have, up = they lift me now }), or let go of all.
			-- With pop one of them has burst. Without a basket near it only asks whether they are enough by now
			Float = { args = T.struct({ on = T.boolean, pop = T.optional(T.boolean) }), rate = 4 },
			-- I hit the gong, as large as I am
			Gong = { args = T.none, rate = 1 },
			-- I lean on the dog with all I am, a house at least (-> { ok }): he rolls away from me for ten seconds
			Lean = { args = T.none, rate = 1 },
			-- I stand on the cloud over the beanstalk (-> { ok, stars })
			Top = { args = T.none, rate = 1 },
		},
		Events = {
			-- { what, user, size }: what = "load" | "shot" (size 3: it is the cannon that flies) | "gong" | "top"; { what = "chord", users, stars }: all four dents at once
			"Fact",
		},
		Topics = {
			"Dents", -- player, { stars }: one of those who stood in the four dents; stars = 0 when he had them today already
			"Shot", -- player, { size }
			"Floated", -- player, { seconds }
			"Leant", -- player: he has made room
			"Under", -- player, { stars }: he went under the dog while another one or he himself held him up; 0 = had them today already
			"Watched", -- player, { stars }: he has seen the evening's film to its end; stars = 0 when he had them today already
			"Climbed", -- player, { stars }: he is on top of the beanstalk; stars = 0 when he had them today already
		},
		State = { global = true, profile = true },
		Cues = {
			"Chord", -- the three notes of Bolster on the wet stones, one after the other
		},
	}
end
