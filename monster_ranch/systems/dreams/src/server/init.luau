--[[
	Dreams, server: a STUB. Three sleepers make a dungeon out of place, trouble and wish. Every function is there and answers with nothing; the lane that owns
	Dreams fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Save      depth = floors, seen = { [place] = true }
	Global    open = { [d<n>] = { id, slot, seed, place, trouble, wish, floor, allows, ends, users = { user id }, sleepers = { { line, stuff, size, calls } } } }

	API
	  Dreams:Of(player) -> any
	      the row of open she is in
]]

local Dreams = {
	Name = "Dreams",
	Dependencies = { "Friends", "Big", "Mount", "Bag", "Hold", "Wild" },
	Profile = {
		Version = 1,
		Default = function()
			return { depth = 0, seen = {} }
		end,
	},
}

function Dreams:Of(_player: any): any
	return nil
end

function Dreams.Init(_ctx) end

return Dreams
