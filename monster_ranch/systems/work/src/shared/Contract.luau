--[[
	Work: shown once, done for ever.
]]
return function(T, Content)
	local works = {}
	for _, power in Content.Powers.List do
		works[power.work] = true
	end
	local place = T.key(works)
	return {
		Actions = {
			-- Another workplace, for stars; it stands at once -> { slot }. have = how many stand, so a lost answer costs nothing
			Build = { args = T.struct({ place = place, have = T.integer(0, 12) }), rate = 1 },
			-- This one of mine has just done it here -> { size, hours }: so large is she here, so long takes one work
			Show = { args = T.struct({ place = place, id = T.id }), rate = 1 },
			Rest = { args = T.struct({ place = place }), rate = 2 },
			-- What lies on the tables, onto the washing line -> { works = { { id, uses } } }: what found a free peg
			Fetch = { args = T.none, rate = 1 },
			-- From the lantern at the gate: whoever works there, so large from now on -> { size }
			Tonight = { args = T.struct({ place = place, size = T.integer(0, 3) }), rate = 5 },
			-- Something from the line: buns for a herd, the flower on her side, a biscuit for this wild one, leaves in the air; out of the press:
			-- the medal onto what she rides, dominoes in a row on her ranch, the bridge from her feet the way she looks, the egg cap onto the
			-- egg on her back or (key) one in her nests, the cart behind what she rides; out of the dye tub: the pot of dye onto what she
			-- rides at the washing line, war paint near a wild one, the paint fountain she runs through, the hill's colour at the great
			-- one; out of the call tower: the lullaby shell with one of three pictures (key = the wish) at the washing line, fanfares near a wild
			-- one (spent when the fight begins), the dinner bell and the horn at the great one in her yard; out of the post: the invitation (key = the family of one she has met) and parcels at the washing line, the flying chest
			-- and the camp of a great one of hers; out of
			-- the rain cloud: the dew drop and the watering cans (at the washing line), the bath cloud at the great one, weather on a string out
			-- in the land; out of the collector: the lost button and stardust (at the washing line), the net; out of the dynamo: the glow-worm and the lamps (at the washing line), the thunder ball; out of the copier: paper you, three
			-- of a kind (at the washing line), the mirror and the glass ball at the great one -> { n, key?, till?, coat?, x?, z?, id?, user?, pond? }
			Use = {
				args = T.struct({
					what = T.key({
						buns = true,
						flower = true,
						biscuit = true,
						leaves = true,
						medal = true,
						dominoes = true,
						bridge = true,
						cap = true,
						cart = true,
						dye = true,
						paint = true,
						fountain = true,
						hillcolour = true,
						shell = true,
						fanfares = true,
						dinnerbell = true,
						horn = true,
						invitation = true,
						parcels = true,
						chest = true,
						camp = true,
						dew = true,
						cans = true,
						bathcloud = true,
						weather = true,
						button = true,
						stardust = true,
						net = true,
						glowworm = true,
						lamps = true,
						thunder = true,
						paper = true,
						triple = true,
						mirror = true,
						globe = true,
					}),
					key = T.optional(T.id),
				}),
				rate = 2,
			},
			-- One stone more than any step asks for, against stars, at my press while somebody is at it
			-- -> { n, price } | { short = true }: the stars are for the next step | { done = true }: no more today
			Stone = { args = T.none, rate = 2 },
			-- The candles of my party cake: everybody at home dances around it, tomorrow's visitors come now -> { till }
			Party = { args = T.none, rate = 1 },
			-- A round with whoever works there (shared/Rounds): begun, and played to the end -> { gave = "done" | "hour" | false }
			Join = { args = T.struct({ place = place }), rate = 1 },
			Joined = { args = T.struct({ place = place }), rate = 1 },
			-- The morning has been seen
			Woken = { args = T.none, rate = 1 },
		},
		Events = {
			"Waved", -- { user }: somebody new has crossed my bridge
			"Rung", -- { user, x, z }: a friend has rung the great dinner bell; so lies the way to the gate
			"Blown", -- { user }: somebody has blown the great horn
			"Parcel", -- { user, id }: a friend has sent a treat
			"Camped", -- { user, x, z }: a friend has set up camp there
			"Shaken", -- { user, x, z }: a friend has shaken the glass ball; so lies the way to the gate
		},
		Topics = {
			"Shown", -- player, { place, id }
			"Fetched", -- player, { works = { { id, uses } } }
			"Partied", -- player, { owner = user id, till }: she was there until the cake was eaten, once for everybody who was
		},
		-- session (rain: dew, cans, ponds; collector: stars; dynamo: worm, storm; copier: mirror, globe): { morning = false | { works = { { place, size } }, short }, lamp = hours, speed = { [place] = n } }: with the save enough to count along (Tables.later)
		-- global: crews = { [u<id>] = { [place] = { id, line, stuff, coat, hat, size, away?, done?, on? } } }, heaps = { [u<id>] = { [good] = 0..5 } },
		--          lines = { [u<id>] = { [work id] = uses } }, out = { [u<id>] = { id, till } }: the tray or flower she carries now, party = { [u<id>] = { till, slot } }: they dance around the cake, medals = { [body key] = { kind, land, size } }, bridges = { [u<id>] = { x, y, z, yaw, rise, till } }, carts = { [u<id>] = { till } }, dyes, faces, hills (server/Dye), lullabies, songs (server/Tower), chests, camps (server/Post), lamps (server/Dynamo), papers, snows (server/Copier)
		State = { profile = true, session = true, global = true },
	}
end
