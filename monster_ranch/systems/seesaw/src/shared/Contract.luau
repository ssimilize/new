--[[
	Seesaw: places, seats and the launch. What each payload means: README.md beside this folder; who talks
	to whom in which order: design/CORE_LOOP.md.
]]
return function(T, _Content)
	return {
		Actions = {
			-- id = session.Flight.next.id as the client saw it -> Launch { id, seed, by, jumpers, crew, ruler, last }
			Jump = { args = T.struct({ id = T.integer(1, 1e9) }), rate = 2 },
			-- One number for each jumper: milliseconds beside her landing, 999 = no tap
			-- -> { grades, beat, full, flight = the plan the flight is built from }
			Taps = {
				args = T.struct({ id = T.integer(1, 1e9), taps = T.array(T.integer(-999, 999), 8, 1) }),
				rate = 2,
			},
			-- n = the place (2 to 6) or seat (2 to 3) that is meant, so a double tap buys one -> { places, seats }
			Buy = {
				args = T.struct({ what = T.enum({ "place", "seat" }), n = T.integer(2, 6) }),
				rate = 2,
			},
		},
		Topics = {
			"Launched", -- { id, by, jumpers, crew, grades, beat, full, base }
			"Bought", -- { what, n }
		},
		Cues = {
			"Called", -- launch: the thumb touched Jump, the pets run
			"Leapt", -- index, line: she left the ramp; her shadow ring closes on the plank
			"Tapped", -- index, grade: the tap itself, in the same frame
			"Landing", -- index, line, kg, last
			"Launched", -- { base, beat, full }: the plank snapped, the player is in the air
			"Bought", -- what, n
		},
		State = { profile = true, session = true },
	}
end
