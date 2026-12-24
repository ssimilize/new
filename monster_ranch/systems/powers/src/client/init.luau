--[[
	Powers, client: a STUB, as on the server. Get it with ctx:Get("Powers"). Cues: shared/Contract.luau.

	API
	  Powers:Ready() -> boolean
]]

local Powers = { Name = "Powers" }

function Powers:Ready(): boolean
	return false
end

function Powers.Init(_ctx) end

return Powers
