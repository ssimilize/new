--[[
	Folk, server: a STUB. People with teams of monsters: Muchlings, rivals, champions, cups. Every function is there and answers with nothing; the lane that owns
	Folk fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Save      beaten = { [who] = true }
	Global    out = { [who] = { who, land, x, z } }
	Hears     Ring.Over

	API
	  Folk:Beaten(player, who) -> boolean
]]

local Folk = {
	Name = "Folk",
	Dependencies = { "Ring", "Friends", "Land", "Mount", "Bag", "Story" },
	Profile = {
		Version = 1,
		Default = function()
			return { beaten = {} }
		end,
	},
}

function Folk:Beaten(_player: any, _who: string): boolean
	return false
end

function Folk.Init(_ctx) end

return Folk
