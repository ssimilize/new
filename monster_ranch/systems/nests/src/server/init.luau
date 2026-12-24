--[[
	Nests, server: a STUB. Eggs, and the land in which they hatch. Every function is there and answers with nothing; the lane that owns
	Nests fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Save      eggs = { [e<n>] = { line, coat, way, at, land = false | id, warm = seconds, bed = false | stuff } }, next, carry = false | egg, laid = unix

	API
	  Nests:Give(player, egg) -> string?
	      { line, coat?, way } -> egg id
	  Nests:Carried(player) -> string?
	      egg id
]]

local Nests = {
	Name = "Nests",
	Dependencies = { "Friends", "Home", "Land", "Mount", "Bag" },
	Profile = {
		Version = 1,
		Default = function()
			return { eggs = {}, next = 1, carry = false, laid = 0 }
		end,
	},
}

function Nests:Give(_player: any, _egg: any): string?
	return nil
end

function Nests:Carried(_player: any): string?
	return nil
end

function Nests.Init(_ctx) end

return Nests
