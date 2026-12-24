--[[
	Powers: the trick of your monster, out in the world. It says what was hit; who owns that reacts.
]]
return function(T, _Content)
	local place = T.number(-20000, 20000)
	return {
		Actions = {
			-- Towards x, z; key = the one thing a kitten means -> { ready }
			Cast = { args = T.struct({ x = place, z = place, key = T.optional(T.id) }), rate = 1 },
		},
		Events = {
			"Cast", -- { user, key, power, size, x, z, tx, tz, keys }: to everybody near
		},
		Topics = {
			"Cast", -- player, { key, line, power, stuff, size, shape, x, z, tx, tz, reach, keys }
		},
		Cues = {
			"Cast", -- the same table as the event
		},
		State = { session = true },
	}
end
