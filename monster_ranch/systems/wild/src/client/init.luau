--[[
	Wild, client: a STUB, as on the server. Get it with ctx:Get("Wild"). Cues: shared/Contract.luau.

	API
	  Wild:Row(key) -> any
	  Wild:Body(key) -> any
	      critter
	  Wild:Near(at, reach) -> { any }
	      rows
]]

local Wild = { Name = "Wild", Dependencies = { "Big", "Land" } }

function Wild:Row(_key: string): any
	return nil
end

function Wild:Body(_key: string): any
	return nil
end

function Wild:Near(_at: Vector3, _reach: number): { any }
	return {}
end

function Wild.Init(_ctx) end

return Wild
