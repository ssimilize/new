--[[
	Tasks: one to four minutes and a size they want. The server sees by itself when one is solved: nobody says "done" to it.
]]
return function(T, _Content)
	local small = T.integer(0, 99)
	return {
		Actions = {
			-- I start it: lie down across the gap, stand in the footprints -> what the kind says, always { fit = word? }
			Begin = { args = T.struct({ task = T.id }), rate = 2 },
			-- One gesture in it: hold, find, ... The words of a kind: shared/Kinds/<Kind>.luau
			Act = { args = T.struct({ task = T.id, what = T.id, n = T.optional(small) }), rate = 6 },
			Leave = { args = T.none, rate = 2 },
			-- In at one mouse hole, out at another (shared/Slide) -> { fit }; without `to` behind whoever has just gone in
			Slide = { args = T.struct({ from = T.id, to = T.optional(T.id) }), rate = 2 },
		},
		Events = {
			"Solved", -- { task, kind, stars, flags = { won, new, s }? }: one I helped with; stars 0 = paid already in this game day
			"Boo", -- { x, z, studs, stars }: I startled a wild one that stood there
			"Oops", -- { task, what }: a wrong body, something funny happens to me
		},
		Topics = {
			"Done", -- player, { task, kind, land, paid }
			"Opened", -- nil, { task, kind, land, x, z }
		},
		Cues = {
			"Began", -- kind: I am in the middle of one
			"Ended", -- kind, solved
		},
		State = { profile = true, session = true, global = true },
	}
end
