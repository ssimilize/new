--[[
	Together: everything players do for each other. What each payload means: README.md beside this folder.
]]
return function(T, Content)
	local line = T.key(Content.Lines.ById)
	local none = T.none
	local function way(value: any): (boolean, string?)
		if
			type(value) ~= "string"
			or #value > 120
			or #value % 2 ~= 0
			or not string.match(value, "^[%w_%-]*$")
		then
			return false, "expected a way"
		end
		return true
	end
	return {
		Actions = {
			-- My heaviest pet waits beside your ramp and jumps last in your next launch; user nil = she comes home
			Help = { args = T.struct({ user = T.optional(T.userId) }), rate = 2 },
			-- The owner sends the guest who waits home
			Decline = { args = T.struct({ user = T.userId }), rate = 2 },
			-- On the plaza pad in the 20 seconds before the Great Launch; off = down again -> { at }
			Join = { args = T.struct({ off = T.optional(T.boolean) }), rate = 2 },
			-- Where I am in the window, twice a second; rings = course hundredths passed since the last call
			Side = {
				args = T.struct({
					t = T.integer(0, 9000),
					x = T.integer(-250, 250),
					y = T.integer(-120, 120),
					rings = T.optional(T.array(T.integer(0, 9000), 12)),
				}),
				rate = 4,
			},
			-- A try on this week's course -> { week, plan }
			Course = { args = none, rate = 1 },
			-- The way of the best try, for friends to fly beside
			Way = { args = T.struct({ way = way }), rate = 1 },
			Wave = { args = T.struct({ kind = T.enum({ "hello", "dance", "heart" }) }), rate = 1 },
			-- A hand held up to somebody; when both do it within five seconds it claps
			Five = { args = T.struct({ user = T.userId }), rate = 2 },
			-- One a day for each ranch; line = my own pet that gets a heart for it
			Sticker = {
				args = T.struct({ user = T.userId, sticker = T.id, line = T.optional(line) }),
				rate = 2,
			},
			-- A heart from the jar of hearts for a pet of mine
			Heart = { args = T.struct({ line = line }), rate = 3 },
			-- I fly along on the owner's next jump; user nil = no
			Along = { args = T.struct({ user = T.optional(T.userId) }), rate = 2 },
			-- One of my pets onto the tower; x = hundredths of half the width below -> { x } where she stands
			Stack = { args = T.struct({ line = line, x = T.integer(-100, 100) }), rate = 2 },
			-- I play bubble tag, or no more
			Tag = { args = T.struct({ on = T.boolean }), rate = 3 },
			-- I had the bubble and touched somebody
			Pass = { args = T.struct({ user = T.userId }), rate = 4 },
		},
		Events = {
			"Helped", -- { stars, metres, name, line, mine }: mine = I was the helper
			"Go", -- { launch, riders = { { user, name, line, kg } } } in the order of the jump
			"Sides", -- { u<id> = { t, x, y } } of the others
			"Together", -- { rings, stars } after my Great Launch
			"Cheer", -- { user, name, riders }: everybody is home, this one came last
			"CourseDone", -- { week, points, share, medal, best, new, hearts }
			"Waved", -- { user, kind }
			"Hand", -- { user, to }
			"Clap", -- { a, b }
			"Stuck", -- { user, name, sticker, heart }: on my ranch
			"Popped", -- { user, name }: the bubble is gone, this one gets the hearts
			"Aboard", -- { user, plan }: the owner jumped, I am in the air too
		},
		Topics = {
			"Helped", -- player = the helper, { owner, stars }
			"GreatOver", -- player = a rider, { riders, order, last }
			"CourseDone", -- { week, points, share, medal, new }
			"TowerBuilt", -- player = who has a pet in a full tower, { pets }
			"TagPlayed", -- player, { players }: a round of bubble tag to its end
			"StickerLeft", -- player = the visitor, { owner, sticker }
		},
		Cues = {
			"GreatSoon", -- seconds: the pad opens
			"GreatGone", -- riders
			"FriendPassed", -- { name, metres }
			"Clapped", -- { a, b }
		},
		State = { profile = true, session = true, global = true },
	}
end
