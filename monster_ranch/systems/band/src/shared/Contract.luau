--[[
	Band: pets on a stage, one thumb that conducts. What each payload means: README.md beside this folder.
]]
return function(T, Content)
	local none = T.none
	local part = T.enum({ "drum", "bass", "tune", "second", "chop", "arp", "shake", "choir" })
	return {
		Actions = {
			-- My pet plays; part = the place I wish for -> { part }
			Sit = { args = T.struct({ line = T.key(Content.Lines.ById), part = T.optional(part) }), rate = 4 },
			-- She comes down again; part nil = all of mine
			Stand = { args = T.struct({ part = T.optional(part) }), rate = 4 },
			-- A song of a world I have been to
			Song = { args = T.struct({ world = T.key(Content.Worlds.ById) }), rate = 2 },
			-- The stick is mine; off = somebody else may
			Conduct = { args = T.struct({ off = T.optional(T.boolean) }), rate = 2 },
			-- How wild, 0 to 10; hit = a beat with the thumb, 3 on it, 2 near, 1 anywhere
			Lead = {
				args = T.struct({ e = T.integer(0, 10), hit = T.optional(T.integer(1, 3)) }),
				rate = 9,
			},
			-- Eight bars as they were conducted (Rules.pack)
			Tape = { args = T.struct({ way = T.string(64, 64) }), rate = 1 },
			-- I played on the last recording and want it on my ranch too
			Keep = { args = none, rate = 1 },
			-- My ranch plays its recording
			Play = { args = T.struct({ on = T.boolean }), rate = 2 },
		},
		Events = {
			"Hit", -- { user, hit }: the conductor struck a beat
			"Taped", -- { name, mine, song }: a recording is ready
		},
		Topics = {
			"Seated", -- player, { line }: a pet of theirs took a place
			"BandPlayed", -- player = the conductor, { pets, players, song }
		},
		Cues = {},
		State = { profile = true, global = true },
	}
end
