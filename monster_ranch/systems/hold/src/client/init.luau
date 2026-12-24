--[[
	Hold, client: a STUB, as on the server. Get it with ctx:Get("Hold"). Cues: shared/Contract.luau.

	API
	  Hold:Now() -> any
	      what sits in my hands
]]

local Hold = { Name = "Hold", Dependencies = { "Big" } }

function Hold:Now(): any
	return nil
end

function Hold.Init(_ctx) end

return Hold
