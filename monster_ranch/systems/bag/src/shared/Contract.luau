--[[
	Bag: everything a player carries. No action changes it: other systems do, on the server.
]]
return function(_T, _Content)
	return {
		Events = {
			"Got", -- { kind, id, n, why }: it flies to its place
		},
		Topics = {
			"Got", -- player, { kind, id, n, why }
		},
		State = { profile = true },
	}
end
