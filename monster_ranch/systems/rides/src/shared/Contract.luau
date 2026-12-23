--[[
	Rides: on the head of a giant, two friends on one, races of the small ones. What each payload means: README.md beside
	this folder.
]]
return function(T, Content)
	local none = T.none
	return {
		Actions = {
			-- Onto the head of my own pet
			Mount = { args = T.struct({ line = T.key(Content.Lines.ById) }), rate = 2 },
			-- Up to a friend who rides
			Climb = { args = T.struct({ user = T.userId }), rate = 2 },
			-- Down again, driver or passenger
			Off = { args = none, rate = 3 },
			-- Where she walks: tenths of a stud, hundredths of a turn; still = she stands
			Walk = {
				args = T.struct({
					x = T.integer(-5000, 5000),
					z = T.integer(-5000, 5000),
					r = T.integer(-400, 400),
					still = T.optional(T.boolean),
				}),
				rate = 8,
			},
			-- Something she does with somebody on her head
			Trick = { args = T.struct({ kind = T.enum({ "hop", "nap", "wake", "spray" }) }), rate = 2 },
			-- The small ones of my ranch run
			Race = { args = none, rate = 1 },
			-- Come on! plot = where the race is
			Cheer = { args = T.struct({ plot = T.integer(1, 8), lane = T.integer(1, 5) }), rate = 9 },
		},
		Events = {
			"Walked", -- { user, x, z, r, still }: to everybody else
			"Did", -- { user, kind }: to everybody else
		},
		Topics = {
			"RideBegan", -- player, { line, with = user? }
			"RaceRun", -- player, { count }
		},
		Cues = {},
		State = { global = true },
	}
end
