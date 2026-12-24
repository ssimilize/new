--[[
	Wild: monsters nobody owns. They travel as a buffer, never as state.
]]
return function(T, _Content)
	return {
		Actions = {
			-- Ids in the herd the client knows nothing about -> { rows = { { id, line, stuff, coat, way } } }
			Who = { args = T.struct({ ids = T.array(T.integer(1, 65535), 40, 1) }), rate = 4 },
		},
		Events = {
			"Herd", -- buffer, 8 bytes a monster: shared/Herd.luau
			"Gone", -- { ids = { id } }: never to come back
		},
		Topics = {
			"Came", -- nil, { key, line, way }
			"Left", -- nil, { key, why }
		},
	}
end
