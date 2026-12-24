--[[
	Powers, server: a STUB. The trick of your monster, out in the world. Every function is there and answers with nothing; the lane that owns
	Powers fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Session   ready = unix, when it may again

	API
	  Powers:RegisterTargets(name, fn)
	      fn(x, z, reach) -> keys: more that can be hit; things of the land are there by themselves
]]

local Powers = {
	Name = "Powers",
	Dependencies = { "Big", "Mount", "Friends", "Land" },
}

function Powers:RegisterTargets(_name: string, _fn: (number, number, number) -> { string }): () end

function Powers.Init(_ctx) end

return Powers
