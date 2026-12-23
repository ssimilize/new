--[[
	Shop: looks for Robux, for oneself or for a friend. What each payload means: README.md beside this folder.
	The money itself never comes through here: the platform asks, takes and sends a receipt to the server.
]]
return function(T, Content)
	return {
		Actions = {
			-- Before the platform's window opens: what is wanted and for whom (0 = oneself) -> { product }
			Plan = {
				args = T.struct({ id = T.key(Content.Shop.ById), to = T.integer(0, 2 ^ 53) }),
				rate = 2,
			},
			-- A present that waits gets another name on it (0 = keep it) -> { kept }
			Send = {
				args = T.struct({ receipt = T.string(80, 1), to = T.integer(0, 2 ^ 53) }),
				rate = 2,
			},
		},
		Events = {
			"Bought", -- { id }: it is hers now
			"Sent", -- { id, name }: a friend has it
			"Present", -- { id, from }: somebody gave her this
			"Waits", -- { id, name }: paid, and waits for a friend or for a name
		},
		Topics = {
			"Bought", -- { id, gift }
		},
		State = { profile = true },
	}
end
