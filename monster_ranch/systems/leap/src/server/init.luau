--[[
	Leap, server: a STUB. The seesaw as the best way to travel. Every function is there and answers with nothing; the lane that owns
	Leap fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Session   now = false | { id, seam, to, at, seconds }

	API
	  Leap:Now(player) -> any
	      the flight she is on
]]

local Leap = {
	Name = "Leap",
	Dependencies = { "Big", "Mount", "Land", "Bag" },
}

function Leap:Now(_player: any): any
	return nil
end

function Leap.Init(_ctx) end

return Leap
