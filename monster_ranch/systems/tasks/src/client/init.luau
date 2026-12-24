--[[
	Tasks, client: a STUB, as on the server. Get it with ctx:Get("Tasks"). Cues: shared/Contract.luau.

	API
	  Tasks:Now() -> any
	      what I am doing
]]

local Tasks = { Name = "Tasks" }

function Tasks:Now(): any
	return nil
end

function Tasks.Init(_ctx) end

return Tasks
