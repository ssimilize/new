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
			-- One of the other two stays where she stands, in the size it has
			Set = { args = T.struct({ id = T.id }), rate = 2 },
			-- It comes back, its lights too; without an id all of them
			Whistle = { args = T.struct({ id = T.optional(T.id) }), rate = 2 },
		},
		Events = {
			"Joined", -- { id, line, stuff, way, tell }: tell = no hands and no egg show it, so a label does
			"Remembered", -- { id, kind, holds, grew }: a picture for its album; grew = it can hold a bigger body now
		},
		Topics = {
			"Joined", -- player, { id, line, stuff, way }
			"Home", -- player, { families = { line } }: their own land has opened, their lights come home
			"Remembered", -- player, { id, kind }
			"Page", -- player, { line, stuff, look = false | coat, first }: new in her book; first = the page itself is new
			"Trusted", -- player, { line, hearts, full }
			"Team", -- player, {}: who walks along, or how they look
			"Out", -- player, { key, on }: one was set down, or came back
		},
		State = { profile = true, global = true },
	}
end
