--[[
	Bag: everything a player carries. No action changes it: other systems do, on the server.
]]
return function(_T, _Content)
	return {
		Events = {
			"Got", -- { kind, id, n, why }: it flies to its place
			"Hem", -- { kind, n }: it found no room and flies to the hem of the folded land
		},
		Topics = {
			"Got", -- player, { kind, id, n, why }
		},
		State = { profile = true },
	}
end
