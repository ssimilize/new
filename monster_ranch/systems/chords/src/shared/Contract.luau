--[[
	Chords: six ways in which several of you together make it right (design/wild/WAYS.md 8, 10, 20, 21, 29, 30).
]]
return function(T, _Content)
	return {
		Actions = {
			Dare = { args = T.struct({ id = T.id }), rate = 2 }, -- a ring against the braggart
		},
		Events = {
			"Met", -- { way, line, stuff, egg = boolean, heart = boolean }: the end of a way, for you
			"Guest", -- { line, stuff, n }: n = 0 it comes along, 1 to 3 it has seen something new
		},
		Topics = {
			"Met", -- player, { way, line, stuff }
		},
		-- profile: open = { [way] = true }, met = { [way] = true }, guest = false | { id, line, stuff, land, back, did }      session: open = { [way] = true }: open for her now and rested
		State = { profile = true, session = true, global = true },
	}
end
