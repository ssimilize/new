--[[
	Ring, server: a STUB. Monster battles: a beat, a body, a clash. Every function is there and answers with nothing; the lane that owns
	Ring fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Global    fights = { [f<n>] = { id, kind, x, z, beat, at, ends, foe = { key, line, stuff, coat, name, body, max, stars },
	                              sides = { [u<id>] = { user, key, line, body, stars, charge, answered } } } }

	API
	  Ring:Start(players, foe) -> (string?, string?)
	      -> fight id | nil, why. foe = { key, line, stuff, coat?, size, kind = "wild" | "rival" | "champion" | "friend", team?, brain?, name? }
	  Ring:Of(player) -> any
	      the fight she is in: a row of fights
	  Ring:Stop(fight, why)
]]

local Ring = {
	Name = "Ring",
	Dependencies = { "Big", "Mount", "Friends", "Wild" },
}

function Ring:Start(_players: { any }, _foe: any): (string?, string?)
	return nil, "Not just now."
end

function Ring:Of(_player: any): any
	return nil
end

function Ring:Stop(_fight: string, _why: string): () end

function Ring.Init(_ctx) end

return Ring
