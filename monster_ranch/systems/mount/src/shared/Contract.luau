--[[
	Mount: you and your lead monster are one body: where it is, who may move it.
]]
return function(T, _Content)
	local place = T.number(-20000, 20000)
	return {
		Actions = {
			-- Five times a second while moving, once when standing still. on = the key she stands on
			Walk = {
				args = T.struct({
					x = place,
					y = T.number(-500, 4000),
					z = place,
					r = T.number(-10, 10),
					on = T.optional(T.id),
				}),
				rate = 8,
			},
			-- Down from the monster, or up again
			Foot = { args = T.struct({ on = T.boolean }), rate = 2 },
			-- Up behind a friend who rides a house or a hill, and down again
			Climb = { args = T.struct({ user = T.userId }), rate = 2 }, -- { asked = true }: she has to say yes first
			Lift = { args = T.struct({ user = T.userId }), rate = 2 }, -- yes, up with you
			Off = { args = T.none, rate = 2 },
			-- The other way round: whom I carry I do not want up there any more. From then on she has to ask again
			Down = { args = T.struct({ user = T.userId }), rate = 2 },
		},
		Events = {
			"Put", -- { x, y, z, why }: the server moved you, be there now
			-- { a = user, b = user | false, rider = id | false, x, z = where the other one stands, lights = { a has one more, b too } }:
			-- two monsters have touched noses. To everybody
			"Noses",
		},
		Topics = {
			"Crossed", -- player, { land, from }
			"Dipped", -- player, { stuff }: a bath
			"Footed", -- player, { on }: down from her monster, or on again
			"Nosed", -- player, { other = "u<user>" | id of a rider, light = whether it was worth one }: two noses have touched
			"Freed", -- player, { why }: nobody holds her any more
		},
		Cues = {
			"Popped", -- size, was: my own body
			"Landed", -- force, 0 to 1
			"Crossed", -- land
			"Taken", -- why, or false
			"Nosed", -- user, other = user | id of a rider, at: their noses touch (everybody's screen)
			"Afoot", -- user, on: somebody hops off, or is on again (everybody's screen)
		},
		State = { session = true, global = true },
	}
end
