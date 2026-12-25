--[[
	Home: a player's ranch: its place, what stands there, who may touch it. x and z are studs in its own frame (shared/Rules).
	Place, Move and Away work on the ranch one stands on: the own one, or one where one is invited.
]]
return function(T, _Content)
	local cell = T.integer(-48, 48)
	local turn = T.integer(0, 7)
	local slot = T.id
	local ask = T.optional(T.integer(1, 1e9)) -- the same number once more: the first answer got lost
	-- On the ground x and z are studs; on = slot of what carries it (shared/Stack): then they are cells of its top
	local function where(more)
		more.x, more.z, more.turn = cell, cell, turn
		more.on, more.at = T.optional(slot), T.optional(T.enum({ "top", "heart", "shelf", "corner" }))
		more.n = T.optional(T.integer(1, 8))
		more.user = T.optional(T.userId) -- whose ranch I mean: elsewhere it does nothing
		return T.struct(more)
	end
	return {
		Actions = {
			-- A kitten-sized thing of a land goes into the bag -> { recipe }
			Pocket = { args = T.struct({ key = T.id }), rate = 2 },
			-- One out of the bag -> { slot }. case = a suitcase (save, cases): everything that was in and on it comes along
			Place = {
				args = where({ recipe = T.string(48, 3), case = T.optional(slot), ask = ask }),
				rate = 6,
			},
			Move = { args = where({ slot = slot }), rate = 6 },
			-- Into the bag -> { slot, case? }: what carries something goes as a suitcase, furnished
			Away = { args = T.struct({ slot = slot, user = T.optional(T.userId), ask = ask }), rate = 6 },
			-- More of the same, one after the other as long as bag, stars and ground reach -> { slots }
			Row = {
				args = T.struct({
					slot = slot,
					user = T.optional(T.userId),
					to = T.array(T.struct({ x = cell, z = cell, turn = turn }), 10, 1),
					ask = ask,
				}),
				rate = 2,
			},
			-- A second one beside it, with all that is on and in it, as large as the lights allow -> { slot, slots }
			Copy = { args = T.struct({ slot = slot, user = T.optional(T.userId), ask = ask }), rate = 2 },
			-- One of three sets of sizes for the whole ranch; keep = this is how it is now -> { sizes = n }
			Mood = { args = T.struct({ n = T.integer(1, 3), keep = T.boolean }), rate = 1 },
			-- A finished piece of content/Decor, made of stuff and stars, into the bag -> { count }. have = how many I know of,
			-- so a lost answer never costs twice
			Make = { args = T.struct({ id = T.id, have = T.integer(0, 999) }), rate = 3 },
			-- The next home step -> { step }. to = the step I want: asked twice it is one
			Step = { args = T.struct({ to = T.integer(2, 10) }), rate = 1 },
			-- What stands at a site; rev = what I know -> { rev, may = I may build there, guests, pals, pieces = { { slot, recipe, x, z, turn } }
			-- | nil: nothing changed }
			Look = { args = T.struct({ site = T.id, rev = T.integer(0, 1e9) }), rate = 4 },
			-- May change sizes and pieces here
			Invite = { args = T.struct({ user = T.userId, on = T.boolean }), rate = 2 },
			-- A visitor at my home: its present into the bag, and it remembers me -> { gift = { kind, id, n } | nil, likes, joined? = id }
			Greet = { args = T.struct({ guest = T.id }), rate = 2 },
			-- What those at home did over night, the nth of this morning: I am there -> { gift = { kind, id, n } }
			Prank = { args = T.struct({ n = T.integer(1, 2) }), rate = 2 },
			-- What somebody has kept for her while she was away for long (save: kept): I am at home -> { gift = { kind, id, n } }
			Kept = { args = T.struct({}), rate = 2 },
			-- A treat for a visitor that has given its present, once a visit: it likes it here once more -> { food, likes, joined? }
			Feed = { args = T.struct({ guest = T.id }), rate = 2 },
			-- The present beside the door after the first house: four bricks in a row -> { slots }
			Unwrap = { args = T.struct({}), rate = 2 },
			-- Who may come in at my gate
			Gate = { args = T.struct({ who = T.enum({ "all", "friends", "none" }) }), rate = 2 },
			-- One thing out of my bag into the letterbox of a ranch (step 7), once a day for each
			Post = { args = T.struct({ site = T.id, id = T.string(48, 3) }), rate = 2 },
			-- All that lies in mine, as far as the bag has room -> { got = { { id, from? = name } } }
			Mail = { args = T.struct({}), rate = 2 },
			-- A guest of mine is walked out of the gate, and stays out until tomorrow or until I invite her
			Out = { args = T.struct({ user = T.userId }), rate = 2 },
			-- I have the hammer out: so long the toys here rest for my guests (global: sites[..].rests)
			Hammer = { args = T.struct({ on = T.boolean }), rate = 3 },
			-- At a friend's gate: one of my free lights burns there till the morning; on = false takes it home -> { on }
			Light = { args = T.struct({ user = T.userId, on = T.boolean }), rate = 2 },
			-- At mine: I have found the light this friend has left -> { n = treats }
			Found = { args = T.struct({ user = T.userId }), rate = 2 },
			-- A blanket over a sleeper of this ranch; at mine: off again -> { from, user } who it was
			Tuck = { args = T.struct({ user = T.userId, name = T.id }), rate = 2 },
			-- Takes me to the gate of a ranch
			Visit = { args = T.struct({ site = T.id }), rate = 1 },
		},
		Events = {
			"Rises", -- { user }: to everybody: the one underneath gets up for the first time
			"Brings", -- { recipe, line }: a guest of the week gave this, it lies in the bag (or stands at home when that is full)
			"Picture", -- { user }: a friend's light made one of us a hill for the first time; the picture hangs at home
			"First", -- { user, slot, stars }: this kind of thing has found its place for the first time; whose ranch, where
			"Found", -- { user }: this friend has found the light I left at the gate
			"Lights", -- { families = { line } }: a land has opened and the lights of these come home
		},
		Topics = {
			"Placed", -- player, { slot, recipe, owner = user id }
			"Stepped", -- player, { step }
			"Greeted", -- player, { line, likes, joined? }: a visitor was thanked
			"Bloomed", -- player, { slot, recipe }: a seed has become what it is
			"Visited", -- player, { owner = user id }: walked in, once a day for each ranch
			"Changed", -- player, { owner = user id, rev }: something stands, moved, grew or went
			"Rises", -- player, { site }: the one underneath wants to get up, for the first time; walk plays it
			"Moved", -- player, { site }: the ranch sets off, once for each walk
			"Up", -- player, { site, woke }: once each time she comes in: her first step of her own, or 25 seconds. woke = she woke at her gate
		},
		Cues = {
			"Placing", -- true while the player builds
			"Tells", -- { name, act, at }: she wakes at home, and this one says that something has happened to it
		},
		-- session: { site = id | false, lights, free, held = false | why the next step waits, morning = { { name, x, z, y?, act? } },
		-- pranks = { { id, who, x, z, spot, day, done? } }: a new list when a real day turns, also in the middle of the game; up = true: topic Up,
		-- missed = 0..2: how many of Config.MISSED she was away, set with morning }. profile: kept = false | { kind, id, n } waits for action Kept; lights of the home, all and those nobody uses
		State = { profile = true, session = true, global = true },
	}
end
