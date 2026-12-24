--[[
	Crumbs: nobody asks for one. The server sees where she walks and says what she has found.
]]
return function(_T, _Content)
	return {
		Actions = {},
		Events = {
			"Found", -- { x, z = of its cell, n, stuff, left = units, at = unix }: it flies into the bag; left at that moment
		},
		Topics = {},
		State = { profile = false, session = false, global = false },
	}
end
