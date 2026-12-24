--[[
	Hills, client: a STUB, as on the server. Get it with ctx:Get("Hills"). Cues: shared/Contract.luau.

	API
	  Hills:Awake() -> any
	      the row awake
]]

local Hills = { Name = "Hills", Dependencies = { "Big" } }

function Hills:Awake(): any
	return nil
end

function Hills.Init(_ctx) end

return Hills
