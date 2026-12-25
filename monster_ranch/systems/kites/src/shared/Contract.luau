--[[
	Kites: on a windy hilltop the hero holds the rope and her monster is the kite (design/wild/MORE.md 7).
]]
return function(T, _Content)
	return {
		Actions = {
			-- Where she stands beside her peg while she holds the rope (studs to the side, held within Config.FAR); off = she lets go
			Stand = { args = T.struct({ x = T.number(-20, 20), off = T.optional(T.boolean) }), rate = 8 },
		},
		Events = {
			"Caught", -- { id, kind }: your kite has it
			"Sheep", -- { gently }: it stands on its feet again, or it has bounced off
			"Nosed", -- { hill, a, b }: two kites touch (keys of their rows); to everybody
			"Done", -- { n, stars }: the rope is in; how many things hang on the line, what the minutes were worth
		},
		Topics = {
			"Flown", -- player, { land, n, sheep }: she has flown hers; n things were caught
			"Nosed", -- player, { other }: her kite has touched another one
		},
		-- global: hills = { [hill] = false | { seed, from, till, why, kites } }, lines = { [hill] = { sun, things } }: server/init
		State = { profile = true, global = true },
	}
end
