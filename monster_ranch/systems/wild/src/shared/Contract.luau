--[[
	Wild: monsters nobody owns. They travel as a buffer, never as state.
]]
return function(T, _Content)
	return {
		Actions = {
			-- Ids in the herd the client knows nothing about -> { rows = { { id, line, stuff, coat, way } } }
			Who = { args = T.struct({ ids = T.array(T.integer(1, 65535), 40, 1) }), rate = 4 },
			-- Lights into the bowl at her own gate; 0 = out again.
			Bowl = { args = T.struct({ lights = T.integer(0, 3) }), rate = 4 },
		},
		Events = {
			"Herd", -- buffer, 8 bytes a monster: shared/Herd.luau
			"Gone", -- { ids = { id }, joined = true | nil }: never to come back; joined: it is somebody's friend now
			"Woke", -- { line, x, z }: this family comes out from under its blanket, for you
		},
		Topics = {
			"Came", -- nil, { key, line, way }
			"Left", -- nil, { key, why }
		},
		State = { profile = true, session = true }, -- marks; blankets = { [line] = { x, z, r, knots } }
		Cues = {
			"Bowed", -- { key, id, line, stuff, size }: this one asks YOU to play; that is how a fight begins
			"Rested", -- { key }: it has given up asking
		},
	}
end
