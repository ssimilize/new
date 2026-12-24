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
			Climb = { args = T.struct({ user = T.userId }), rate = 2 },
			Off = { args = T.none, rate = 2 },
		},
		Events = {
			"Put", -- { x, y, z, why }: the server moved you, be there now
		},
		Topics = {
			"Crossed", -- player, { land, from }
			"Dipped", -- player, { stuff }: a bath
			"Footed", -- player, { on }: down from her monster, or on again
			"Freed", -- player, { why }: nobody holds her any more
		},
		Cues = {
			"Popped", -- size, was: my own body
			"Landed", -- force, 0 to 1
			"Crossed", -- land
			"Taken", -- why, or false
			"Afoot", -- user, on: somebody hops off, or is on again (everybody's screen)
		},
		State = { session = true, global = true },
	}
end
