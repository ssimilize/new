--[[
	Work, client: a STUB, as on the server. Get it with ctx:Get("Work"). Cues: shared/Contract.luau.

	API
	  Work:Places() -> { [string]: any }
]]

local Work = { Name = "Work" }

function Work:Places(): { [string]: any }
	return {}
end

function Work.Init(_ctx) end

return Work
