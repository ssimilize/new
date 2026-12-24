--[[
	Friends: the monsters a player owns, what each can hold, and what each family thinks of her.
]]
return function(T, Content)
	local function orNone(check: any)
		return function(value: any): (boolean, string?)
			if value == "none" then
				return true
			end
			return check(value)
		end
	end
	return {
		Actions = {
			-- The first one is the lead
			Team = { args = T.struct({ ids = T.array(T.id, 3, 1) }), rate = 2 },
			-- An empty name gives the family's name back
			Name = { args = T.struct({ id = T.id, name = T.string(24) }), rate = 0.5 },
			Dress = {
				args = T.struct({
					id = T.id,
					coat = T.optional(orNone(T.key(Content.Coats.ById))),
					hat = T.optional(orNone(T.key(Content.Toys.HatById))),
				}),
				rate = 3,
			},
		},
		Events = {
			"Joined", -- { id, line, stuff, way }
			"Remembered", -- { id, kind, holds }: a picture for its album
		},
		Topics = {
			"Joined", -- player, { id, line, stuff, way }
			"Remembered", -- player, { id, kind }
			"Trusted", -- player, { line, hearts, full }
			"Team", -- player, {}: who walks along, or how they look
		},
		State = { profile = true },
	}
end
