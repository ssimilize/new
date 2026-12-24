--[[
	Tasks: one to four minutes and a size they want: mouse holes, wrong-size problems, races, herds.
]]
return function(T, _Content)
	return {
		Actions = {
			Begin = { args = T.struct({ task = T.id }), rate = 1 },
			-- I stand at its end -> { stars }
			Done = { args = T.struct({ task = T.id }), rate = 1 },
		},
		Topics = {
			"Done", -- player, { task, kind, land }
		},
		State = { profile = true, session = true, global = true },
	}
end
