--[[
	Home, client: a STUB, as on the server. Get it with ctx:Get("Home"). Cues: shared/Contract.luau.

	API
	  Home:Root(key) -> any
	      instance of a piece
	  Home:Placing() -> boolean
	      the player builds
]]

local Home = { Name = "Home", Dependencies = { "Big", "Land" } }

function Home:Root(_key: string): any
	return nil
end

function Home:Placing(): boolean
	return false
end

function Home.Init(_ctx) end

return Home
