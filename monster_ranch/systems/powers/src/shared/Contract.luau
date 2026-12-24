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
			-- To everybody who can see it: the topic Cast without line and reach
			"Cast",
		},
		Topics = {
			-- player, { id, key, line, power, stuff, size, shape, x, z, tx, tz, reach, land, keys, step, from = false | key of a thing,
			-- meet = false | id of Meetings, awake = 1 | 2: how long things stay awake, quiet = boolean }
			"Cast",
			"Met", -- player, { meet, users = { userId }, x, z, size }: two powers became a wonder
		},
		Cues = {
			"Cast", -- the same table as the event; the own one at the touch, with id = 0
		},
		State = { session = true, global = true },
	}
end
