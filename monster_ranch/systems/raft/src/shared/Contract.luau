--[[
	Raft: Uncle Bob, a giant who swims on his back through the Jelly Lagoon (design/wild/MORE.md 4). One gets on and off without asking.
]]
return function(T, _Content)
	return {
		Actions = {
			Line = { args = T.struct({ on = T.boolean }), rate = 3 }, -- my tail is in the water (I stand still at his rim), or out of it
			Pull = { args = T.none, rate = 4 }, -- a hop: what hangs on it comes out -> { got = id | false }
			Hop = { args = T.none, rate = 6 }, -- I have landed on his belly
			Isle = { args = T.struct({ n = T.integer(1, 5), key = T.integer(0, 8) }), rate = 6 }, -- I do what one does on the n-th islet
		},
		Events = {
			"Fact", -- { what = "catch", user, id, n } | { what = "laugh", at } | { what = "isle", n, user, key, p, done }
		},
		Topics = {
			"Aboard", -- player: she has sat on him for a minute
			"Caught", -- player, { id, size }
			"Laughed", -- player, { size }: she was on him when he laughed
			"Isle", -- player, { id }: one of those who have done what one does there
		},
		State = { profile = true, global = true },
	}
end
