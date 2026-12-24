--[[
	Home, server: a STUB. A player's ranch: where it is, what stands there, who may touch it. Every function is there and answers with nothing; the lane that owns
	Home fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Save      step = 1..10, pieces = { [p<n>] = { recipe, x, z, turn, size } }, next, invited = { [u<id>] = true }
	Global    sites = { [s<n>] = false | { user, name, step, rev } }
	Hears     Big.Sized

	API
	  Home:Site(player) -> any
	      { id, x, z } of content/Lands SITES
	  Home:Owner(x, z) -> any
	      the player whose ranch is here
	  Home:Step(player) -> number
	      1 to 10
	  Home:Pieces(player) -> { [string]: any }
	  Home:May(player, owner) -> boolean
	      may change sizes and pieces there: the owner and who is invited
	  Home:Lights(player) -> number
	      Big of the home: friends + 2 a step (purse "home")
]]

local Home = {
	Name = "Home",
	Dependencies = { "Big", "Land", "Mount", "Friends", "Bag" },
	Profile = {
		Version = 1,
		Default = function()
			return { step = 1, pieces = {}, next = 1, invited = {} }
		end,
	},
}

function Home:Site(_player: any): any
	return nil
end

function Home:Owner(_x: number, _z: number): any
	return nil
end

function Home:Step(_player: any): number
	return 1
end

function Home:Pieces(_player: any): { [string]: any }
	return {}
end

function Home:May(_player: any, _owner: any): boolean
	return false
end

function Home:Lights(_player: any): number
	return 0
end

function Home.Init(_ctx) end

return Home
