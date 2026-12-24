--[[
	Ring, client: a STUB, as on the server. Get it with ctx:Get("Ring"). Cues: shared/Contract.luau.

	API
	  Ring:Fight() -> any
	      my fight: a row of fights
]]

local Ring = { Name = "Ring", Dependencies = { "Big", "Mount" } }

function Ring:Fight(): any
	return nil
end

function Ring.Init(_ctx) end

return Ring
