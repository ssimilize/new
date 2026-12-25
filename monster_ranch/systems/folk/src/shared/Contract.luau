--[[
	Folk: people with teams of monsters: Muchlings with sacks, champions, cups, and what friends do for each other: swaps and gifts.
]]
return function(T, _Content)
	return {
		Actions = {
			-- I stand before somebody and want to play -> { fight }
			-- (a camp is "camp_<land>")
			Greet = { args = T.struct({ who = T.id }), rate = 1 },
			-- Now, with this body, at the knot of my sack -> { step } or { slip = "size" | "still" } or { id, line, stuff }: somebody is out
			Untie = { args = T.none, rate = 4 },
			-- The Small Cup or the Great Cup, at the lanterns of a square; once more while they still wait: no, thanks -> { cup = id | false }
			Cup = {
				args = T.struct({
					cup = function(value)
						return value == 3 or value == 8, "expected 3 or 8"
					end,
				}),
				rate = 0.5,
			},
			-- Swaps: I ask somebody beside me, or say yes -> { swap }
			Offer = { args = T.struct({ user = T.userId }), rate = 1 },
			-- No, thanks: whoever has asked me may not ask again for ten minutes
			Wave = { args = T.struct({}), rate = 2 },
			-- Who may invite me me (the settings)
			Asks = {
				args = T.struct({
					who = function(value)
						return value == "all" or value == "friends" or value == "none",
							"expected all, friends or none"
					end,
				}),
				rate = 2,
			},
			-- This one of mine lies on the blanket, or none
			Put = { args = T.struct({ id = T.id }), rate = 2 },
			-- I agree to exactly this -> { done }
			Shake = { args = T.struct({}), rate = 2 },
			Leave = { args = T.struct({}), rate = 1 },
			-- Row n of my swaps: back, if the other one agrees too
			Return = { args = T.struct({ n = T.integer(1, 20) }), rate = 1 },
		},
		Events = {
			"Met", -- { who, won, draw = both laughed, sack = boolean, prize = boolean, owed = his prize had no room and comes later, stars, jar = false | coat, again = a champion who has paid this week, row = so many fires in a row }: how a ring with one of the folk ended for me
			"Swapped", -- { user, got = false | { id, line, stuff } }
			"Patch", -- { law, n }: a new patch on my belt
			"Owed", -- { who }: there is room again, his prize has come
		},
		Topics = {
			"Patch", -- player, { law = the place of the rule in Turns.List, n = patches on her belt }: her first ring won under this rule of the cups
			"Beaten", -- player, { who, kind = "rival" | "champion", land }
			"Freed", -- player, { id, line, stuff, legend }
			"Swapped", -- player, { user, got = false | { id, line, stuff } }
			"Camp", -- player, { land, coat }: her first win of the day at the fire of this land
			"Row", -- player, { n, best }: she has won the n-th fire in a row, from the second one on
			"Cup", -- player, { cup = 3 | 8, sash, wins }: a whole cup played
		},
		State = { profile = true, session = true, global = true },
	}
end
