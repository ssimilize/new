--[[
	Mount, client: a STUB, as on the server. Get it with ctx:Get("Mount"). Cues: shared/Contract.luau.

	API
	  Mount:Place() -> CFrame
	      where my feet stand
	  Mount:Body(user) -> any
	      the critter under a rider; without user mine
	  Mount:Size() -> number
	      mine now
	  Mount:Lead() -> string?
	      body key of what I ride (big asks for the ladder)
	  Mount:Busy() -> string?
	      why the server has me
	  Mount:Take(why)
	      holds input and camera here, before the server has answered
	  Mount:Give(why)
]]

local Mount = { Name = "Mount", Dependencies = { "Big", "Land", "Friends" } }

function Mount:Place(): CFrame
	return CFrame.identity
end

function Mount:Body(_user: number?): any
	return nil
end

function Mount:Size(): number
	return 0
end

function Mount:Lead(): string?
	return nil
end

function Mount:Busy(): string?
	return nil
end

function Mount:Take(_why: string): () end

function Mount:Give(_why: string): () end

function Mount.Init(_ctx) end

return Mount
