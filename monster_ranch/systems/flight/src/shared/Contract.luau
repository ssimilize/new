--[[
	Flight: the running flight. What each payload means: README.md beside this folder; who talks to whom in
	which order: design/CORE_LOOP.md.

	Times are course time in hundredths of a second, places in the window in tenths of a stud, items are
	their number in the course: whole numbers only, so both sides judge exactly the same thing.
]]
return function(T, Content)
	local id = T.integer(1, 1e9)
	local time = T.integer(0, 9000)
	local item = T.integer(1, 999)
	local across, up = T.integer(-250, 250), T.integer(-120, 120)

	-- { t, x, y, t, x, y, ... }: at most 100 samples, 20 seconds of flight
	local numbers = T.array(T.integer(-250, 9000), 300)
	local function way(value: any): (boolean, string?)
		local ok, err = numbers(value)
		if not ok then
			return false, err
		elseif #value % 3 ~= 0 then
			return false, "expected t, x, y for each sample"
		end
		local last = -1
		for i = 1, #value, 3 do
			if not (time(value[i]) and across(value[i + 1]) and up(value[i + 2])) then
				return false, string.format("sample %d is outside", (i + 2) // 3)
			elseif value[i] <= last then
				return false, "samples go back in time"
			end
			last = value[i]
		end
		return true
	end

	-- What happened since the last answer that arrived. Reports and the two closing calls share it.
	local function packet(more: { [string]: any })
		more.id = id
		more.way = way
		more.caught = T.array(item, 250) -- stars and rings, on the dive glow rings and the cell
		more.hit = T.optional(T.array(item, 60)) -- hazards that touched the body
		more.used = T.optional(T.array(T.struct({ slot = T.integer(1, 3), t = time }), 12)) -- tricks
		return T.struct(more)
	end

	return {
		Actions = {
			-- leg 1 = climb, 2 = dive; sent every 0.4 s -> { at = judged up to here } or { gone = true }
			Report = { args = packet({ leg = T.integer(1, 2) }), rate = 4 },
			-- The climb is over at course time t -> { metres, place, rings, record, opened, nest } or { wait }
			Top = { args = packet({ t = time }), rate = 2 },
			-- The nest, and the weather the client sees over it -> { nest, coat, size, seconds }
			Pick = {
				args = T.struct({
					id = id,
					nest = T.integer(1, 9),
					coat = T.optional(T.key(Content.Coats.ById)),
				}),
				rate = 2,
			},
			-- Down on the pad; tap = milliseconds beside the closing ring -> Result (with the egg) or { wait }
			Land = { args = packet({ tap = T.optional(T.integer(-999, 999)) }), rate = 2 },
		},
		Events = {
			"Settled", -- Result: the server ended the flight itself (nothing heard for 30 seconds)
		},
		Topics = {
			"Started", -- { id, by, base, crew }
			"Topped", -- { id, by, metres, place, rings }
			"Landed", -- Result
		},
		Cues = {
			"Began", -- plan
			"Star", -- { value, x, y, fever }
			"Ring", -- { chain, x, y }
			"ChainBroke", -- chain left
			"Fever", -- on
			"Trick", -- { slot, line, trick, duet, seconds }
			"TrickReady", -- slot
			"Hit", -- { hazard, x, y }
			"Free", -- { hazard }: the clay has dropped off, the thread has snapped
			"Peak", -- rings: they fire one by one from here
			"RingFired", -- index, metres
			"NestsShown", -- places
			"EggGiven", -- { seconds }: no choice up there, the one egg floats down into the arms
			"DiveBegan", -- { nest, coat }
			"Glow", -- count, 1 to 8
			"Charged", -- coat
			"PadNear", -- seconds until the ring closes
			"Touchdown", -- bullseye
			"Ended", -- Result: the stick is free again, the egg wobbles
		},
		State = { profile = true, session = true, global = true },
	}
end
