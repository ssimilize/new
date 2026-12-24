--[[
	Dreams, client: a STUB, as on the server. Get it with ctx:Get("Dreams"). Cues: shared/Contract.luau.

	API
	  Dreams:Now() -> any
	      the dream I am in
]]

local Dreams = { Name = "Dreams" }

function Dreams:Now(): any
	return nil
end

function Dreams.Init(_ctx) end

return Dreams
