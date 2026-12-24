--[[
	Story: the first minute, nine footprints, the hearts of the lands, Baron Most.
]]
return function(T, _Content)
	return {
		Actions = {
			-- A film or a step was seen and does not come again
			Seen = { args = T.struct({ step = T.id }), rate = 2 },
		},
		Events = {
			"Film", -- { id }
		},
		Topics = {
			"Step", -- player, { step }
			"Heart", -- player, { land, hearts }
			"Print", -- player, { land }
		},
		State = { profile = true },
	}
end
