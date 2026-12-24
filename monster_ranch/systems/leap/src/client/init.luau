--[[
	Leap, client: a STUB, as on the server. Get it with ctx:Get("Leap"). Cues: shared/Contract.luau.

	API
	  Leap:Now() -> any
	      my flight
]]

local Leap = { Name = "Leap" }

function Leap:Now(): any
	return nil
end

function Leap.Init(_ctx) end

return Leap
