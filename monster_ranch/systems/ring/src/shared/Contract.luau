--[[
	Ring: monster battles. What a hidden choice is, nobody hears before the beat closes.
]]
return function(T, _Content)
	local fight = T.id
	local beat = T.integer(1, 9999)
	return {
		Actions = {
			-- A wild one near me -> { fight }
			Challenge = { args = T.struct({ key = T.id }), rate = 1 },
			-- My body for this beat, the last word counts -> { size }
			Answer = {
				args = T.struct({
					fight = fight,
					beat = beat,
					size = T.integer(0, 3),
					off = T.optional(T.integer(-999, 999)), -- means nothing any more: a tie has a moment of its own
				}),
				rate = 6,
			},
			-- A tie: I have tapped; off = milliseconds beside the touch of the ring, before it below zero
			Shove = {
				args = T.struct({ fight = fight, beat = beat, off = T.integer(-2000, 2000) }),
				rate = 4,
			},
			-- My monster does its trick in this beat; once more: it does not
			Power = { args = T.struct({ fight = fight, beat = beat }), rate = 2 },
			-- Another one of my three; the one that stands there: back again
			Swap = { args = T.struct({ fight = fight, id = T.id }), rate = 2 },
			-- Walk into the fight of a friend of Roblox, or of anybody who holds up the paw
			Join = { args = T.struct({ fight = fight }), rate = 1 },
			-- I hold up the paw: everybody may come. Outside of a fight it is only a sign
			Help = { args = T.none, rate = 1 },

			-- My monster has sat down: a light out of my hand into the hand of a friend in the same fight -> { free }
			Lend = { args = T.struct({ fight = fight, user = T.userId }), rate = 3 },

			Flee = { args = T.struct({ fight = fight }), rate = 1 },
			-- A body of the two has not come to my phone yet: the bow waits for it, 6 s at most, in each fight once; here = now it has
			Stay = { args = T.struct({ fight = fight, here = T.boolean }), rate = 2 },
			-- Against another player; cup = the Big both may use. When she has asked me: yes -> { fight? }

			Duel = {
				args = T.struct({
					user = T.userId,
					cup = function(value)
						return value == 3 or value == 8, "expected 3 or 8"
					end,
				}),
				rate = 1,
			},
		},
		Events = {
			-- { fight, beat, kitten = boolean } or { fight, beat, body }: only for whoever may know it, in a hidden fight
			"Sees",
			-- A tie: they stand nose to nose. { fight, beat, at = the ring touches them, long = seconds it takes, foe = body, foeIndex,
			-- who = { [u<id>] = true } may tap, sides = { u<id> = { body, monster } } }. Then comes Beat
			"Nose",
			-- { fight, beat, at, foe = body, sides = { u<id> = { body, won, tie, even?, spared, power?, gain, got, stars, id, monster, hearts?, shows?, slid?, sprung? } },
			-- lost, shaken, lights, rests, power | false, shows?, slid?, sprung?, over | false, foeStars, foeIndex, learnt? = { u<id> = true } }
			-- hugs = { [u<id>] = true } | nil at the end: it has lost all of it in the body it loves (client/Hug), Config.HUG seconds more;
			-- hearts = it popped in the body it loves: so many she has now; even = a tie that cost nobody a star; shows = its stuff did what it does; slid = its power slid off foil; sprung = its echo hit;
			-- learnt = with this end they know for the first time what this stuff does: the strip of its habit is told (Hud:Trick)
			"Beat",
			-- Somebody who has sat down has lent a light: { fight, from = u<id>, to = u<id>, n }, for everybody in it
			"Lent",
		},
		Topics = {
			"Began", -- player, { fight, kind }
			"Over", -- player, { fight, kind, won, foe = { key, line, stuff, coat, size }, beats, first, lights = of its lights now with her,
			-- hearts = pops in the body it loves, loved = all of them, own = the one on the bridge }: once for everybody in it
			"Trick", -- player, { stuff }: won or lost for the first time against this stuff; from now on she knows its habit
		},
		-- On my screen: a fight begins (row), what I may tap is another now, it is over (won | nil)
		Cues = { "Begins", "Began", "Changed", "Ended" },
		-- profile.Ring.tricks = { [stuff] = true }: the stuffs whose habit she knows (the page of nine in the book)
		State = { global = true, profile = true },
	}
end
