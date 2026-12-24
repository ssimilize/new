--[[
	Work, server: a STUB. A monster does what it was shown, also while you are away. Every function is there and answers with nothing; the lane that owns
	Work fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Save      places = { [work id] = { id, size, since } }, store = { [good] = n }
	Hears     Big.Sized

	API
	  Work:Rate(player, place) -> number
	      units an hour: 1, 2, 5 or 12 by size
	  Work:Store(player) -> { [string]: number }
	      what lies there now
	  Work:Busy(player, id) -> string?
	      the workplace of this monster
]]

local Work = {
	Name = "Work",
	Dependencies = { "Home", "Friends", "Bag", "Big", "Mount" },
	Profile = {
		Version = 1,
		Default = function()
			return { places = {}, store = {} }
		end,
	},
}

function Work:Rate(_player: any, _place: string): number
	return 0
end

function Work:Store(_player: any): { [string]: number }
	return {}
end

function Work:Busy(_player: any, _id: string): string?
	return nil
end

function Work.Init(_ctx) end

return Work
