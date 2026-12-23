--[[
	Star Birth: a giant leaves for the stars and a newborn comes home. What each payload means and in which order
	things happen: README.md beside this folder. The taps come in with Seesaw.Taps, like those of every launch.
]]
return function(T, Content)
	return {
		Actions = {
			-- id = session.Flight.next.id as the client saw it; line = the pet that leaves
			-- -> Show (README), with `born` or `off` in it when that birth is over already
			-- -> { refused = "unknown" | "not_jumping" | "too_light" | "others_light" | "flying" | "busy" }
			Begin = {
				args = T.struct({ id = T.integer(1, 1e9), line = T.key(Content.Lines.ById) }),
				rate = 2,
			},
		},
		-- All three go to everybody on the server, the player too: `user` says whose birth it is
		Events = {
			"Begun", -- Show: the others run up the ramp now
			"Born", -- Born: paid and saved. Also when no tap ever came
			"Off", -- { user, id, why = "left" | "bowl" }: nothing has happened, she still stands on the plank
		},
		Topics = {
			"Born", -- the same Born, for other systems
		},
		Cues = {
			"Left", -- line: she stands on the light end, her friends run now
			"Home", -- line, rank: the newborn stands on the grass
		},
		State = { profile = true },
	}
end
