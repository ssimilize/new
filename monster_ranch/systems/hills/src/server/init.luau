--[[
	Hills, server: a STUB. Every 20 minutes one of the old ones wakes, for the whole server. Every function is there and answers with nothing; the lane that owns
	Hills fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Global    next = unix, awake = false | { key, line, land, x, z, phase = 1..4, size, lights, till, hollow = false | till }

	API
	  Hills:Awake() -> any
	      the row awake
	  Hills:Wake(key) -> boolean
	      g_<land>_<n>
	  Hills:Friend(player, land) -> boolean
	      the Hill of this land is hers
]]

local Hills = {
	Name = "Hills",
	Dependencies = { "Big", "Land", "Mount", "Friends", "Hold", "Bag", "Story" },
}

function Hills:Awake(): any
	return nil
end

function Hills:Wake(_key: string): boolean
	return false
end

function Hills:Friend(_player: any, _land: string): boolean
	return false
end

function Hills.Init(_ctx) end

return Hills
