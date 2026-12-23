--[[
	Pets: the jar of stars, every pet, the team. What each payload means: README.md beside this folder;
	who talks to whom in which order: design/CORE_LOOP.md.
]]
return function(T, Content)
	local line = T.key(Content.Lines.ById)
	local knownCoat = T.key(Content.Coats.ById)
	local function coat(value: any): (boolean, string?)
		if value == "none" then
			return true
		end
		return knownCoat(value)
	end

	return {
		Actions = {
			-- Stars poured since the last call while the thumb is held -> { fed, jar, kg, form }
			Feed = { args = T.struct({ line = line, stars = T.integer(1, 1e300) }), rate = 5 },
			-- Two pets trade everything they have eaten and their star ranks -> { a = kg, b = kg }
			Swap = { args = T.struct({ a = line, b = line }), rate = 3 },
			-- The whole team as it should be: who jumps, in this order, and who flies along
			Team = {
				args = T.struct({ jump = T.array(line, 6, 1), fly = T.array(line, 3) }),
				rate = 3,
			},
			-- An empty name gives her line's name back -> { name }
			Name = { args = T.struct({ line = line, name = T.string(24) }), rate = 0.5 },
			-- What she wears; what is left out stays. "none" takes the coat off, gift 0 the present
			Dress = {
				args = T.struct({
					line = line,
					coat = T.optional(coat),
					gift = T.optional(T.integer(0, 4)),
				}),
				rate = 3,
			},
		},
		Events = {
			"Gift", -- { line, gift }: her hearts opened a scarf (1), hat (2), pose (3) or second pose (4)
		},
		Topics = {
			"Changed", -- { what }: "weight", "team", "look", "line": once after anything others may show
			"Arrived", -- { line }: a line that was not here before
			"Twin", -- { line, twins, family, up }: up = the family gained a rank
			"Fed", -- { line, stars, kg }
			"Grown", -- { line, from, to }: a new form, by food or by a swap
		},
		Cues = {
			"PourStarted", -- line
			"Poured", -- line, stars, kg: about 20 times a second while the thumb is held
			"PourEnded", -- line, kg
			"Evolved", -- line, from, to, long: long = the show of 6 seconds
			"Swapped", -- a, b
			"TeamShown", -- jump, fly: the team as it stands now, for the ruler
			"Reacted", -- line, how: "pet", "name", "dress"
		},
		State = { profile = true },
	}
end
