--[[
	Bodies: the packed shapes of a pet, piece by piece.
]]
return function(T, Content)
	return {
		Actions = {
			-- -> { data = buffer, of = how many pieces there are }
			Get = {
				args = T.struct({
					line = T.key(Content.Lines.ById),
					copy = T.enum({ "1", "2", "3", "4", "1_far", "2_far", "3_far", "4_far", "egg" }),
					from = T.integer(1, 400),
				}),
				rate = 40,
			},
		},
	}
end
