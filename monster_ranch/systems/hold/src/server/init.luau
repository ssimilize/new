--[[
	Hold, server: a STUB. After the fight it sits in your hands. Every function is there and answers with nothing; the lane that owns
	Hold fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Session   now = false | { key, line, stuff, coat, size, game, at, lights, done }
	Hears     Ring.Over

	API
	  Hold:Offer(player, row) -> boolean
	      row = { key?, line, stuff, coat?, size, way, hearts? }; hearts = full trust for the other 29 ways
]]

local Hold = {
	Name = "Hold",
	Dependencies = { "Big", "Wild", "Friends", "Mount", "Bag" },
}

function Hold:Offer(_player: any, _row: any): boolean
	return false
end

function Hold.Init(_ctx) end

return Hold
