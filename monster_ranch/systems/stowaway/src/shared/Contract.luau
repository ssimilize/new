--[[
	Stowaway: somebody in the fur of my giant (way 6). No action: she only changes her size, and the server sees when.
]]
return function(_T, _Content)
	return {
		Actions = {},
		Events = {
			"Slip", -- { level }: it fell in; it waits on the water until she is that large again
			"Found", -- { line, stuff, egg = boolean, heart = boolean }: in my hands
		},
		Topics = {
			"Found", -- player, { line, stuff }
		},
		State = { profile = true, session = true, global = false },
	}
end
