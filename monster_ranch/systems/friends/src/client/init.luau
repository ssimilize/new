--[[
	Friends, client: a STUB, as on the server. Get it with ctx:Get("Friends"). Cues: shared/Contract.luau.

	API
	  Friends:Get(id) -> any
	      its row in monsters
	  Friends:Team() -> { string }
	      ids
	  Friends:Holds(id) -> number
	      0 to 3
	  Friends:Body(key) -> any
	      critter of the two who walk behind; the lead belongs to mount
]]

local Friends = { Name = "Friends", Dependencies = { "Big" } }

function Friends:Get(_id: string): any
	return nil
end

function Friends:Team(): { string }
	return {}
end

function Friends:Holds(_id: string): number
	return 0
end

function Friends:Body(_key: string): any
	return nil
end

function Friends.Init(_ctx) end

return Friends
