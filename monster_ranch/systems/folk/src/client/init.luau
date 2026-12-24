--[[
	Folk, client: a STUB, as on the server. Get it with ctx:Get("Folk"). Cues: shared/Contract.luau.

	API
	  Folk:Near() -> any
	      who would play with me
]]

local Folk = { Name = "Folk" }

function Folk:Near(): any
	return nil
end

function Folk.Init(_ctx) end

return Folk
