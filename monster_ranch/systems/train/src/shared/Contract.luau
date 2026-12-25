--[[
	Train: Baron Most's suction train. Nobody ever says "done": where somebody is, how large, and what was cast the server knows by itself.
]]
return function(T, _Content)
	return {
		Actions = {
			Leave = { args = T.none, rate = 1 }, -- out of the train again, by the ribbon at the edge of the screen
		},
		Events = {
			"Fact", -- { what, room, who?, n?, strip?, back? }: what has just happened in there, for whoever is in there
			"Thanks", -- { stars, inside = boolean }: for each who has helped
		},
		Topics = {
			"Came", -- nil, { land, at }: told before he is here
			"In", -- player, { land }: she has got in
			"Popped", -- player, { land, alone }: the machine has hiccupped, and she was there
			"Gave", -- player, { land }: a folk child has its house back
		},
		State = { profile = true, session = true, global = true },
	}
end
