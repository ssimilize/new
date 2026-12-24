--[[
	Story, client: a STUB, as on the server. Get it with ctx:Get("Story"). Cues: shared/Contract.luau.

	API
	  Story:Step() -> string
]]

local Story = { Name = "Story" }

function Story:Step(): string
	return "mama"
end

function Story.Init(_ctx) end

return Story
