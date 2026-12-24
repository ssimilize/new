--[[
	Things: the baked things of the worlds, asked for by name.
]]
return function(T, _Content)
	return {
		Actions = {
			-- back = no longer needed; names = wanted, near = they stand in her picture already, bake them first -> { never = { those the server will not have },
			-- done = nothing is being baked any more }
			Get = {
				args = T.struct({
					names = T.array(T.string(64, 1), 64),
					back = T.array(T.string(64, 1), 256),
					near = T.optional(T.boolean),
				}),
				rate = 15,
			},
		},
	}
end
