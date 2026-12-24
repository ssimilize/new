--[[
	Nests, client: a STUB, as on the server. Get it with ctx:Get("Nests"). Cues: shared/Contract.luau.

	API
	  Nests:Eggs() -> { [string]: any }
]]

local Nests = { Name = "Nests" }

function Nests:Eggs(): { [string]: any }
	return {}
end

function Nests.Init(_ctx) end

return Nests
