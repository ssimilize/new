--[[
	Milestones: medals come by themselves, nobody asks for one. The only question a player has is a code.
]]
return function(T, _Content)
	return {
		Actions = {
			-- A code -> { system, id }: what it gave. Once in the life of a ranch for each code
			Code = { args = T.struct({ text = T.string(40, 1) }), rate = 1 },
		},
		Events = {
			"Earned", -- { ids = { { stat, step } } }: new medals, all of one moment together
		},
		Topics = {
			"Earned", -- { stat, step }: once for each medal
		},
		State = { profile = true },
	}
end
