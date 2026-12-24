--!strict
--[[
	Brains: how the other one chooses. Each is a habit that a player can find out by watching; none of them looks at the answer.
	A new one is a new row.

		Brains.pick(name, view, rng) -> body
	    view = { bodies = what it may become, last = the body it has (-1: none), most = the largest it can still have,
	             beat = its how manieth change, mine = the body its (first) opponent had in the last beat, or -1 }
		Brains.off(name, rng) -> how far beside the beat it is, 0 to 1: decides ties
		Brains.of(line) -> the habit of this family
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

export type View = { bodies: { number }, last: number, most: number, beat: number, mine: number }
export type Brain = {
	pick: (View, any) -> number?, -- a body it may not have, or nil: a random one of those it may
	off: { number }, -- between these two
}

local BEATEN_BY = { [0] = 1, [1] = 2, [2] = 0, [3] = 0 } -- the smallest body that beats this one

local function script(list: { number }): (View, any) -> number?
	return function(view)
		return list[(view.beat - 1) % #list + 1]
	end
end

local Rows: { [string]: Brain } = {
	-- The very first fight (NUMBERS 11): two surprises, a kitten beats a house and a horse catches a kitten. It never
	-- wins a tie.
	first = { pick = script({ 2, 0, 1, 0 }), off = { 1, 1 } },
	-- As often as a perfect player would: 33, 18, 13, 36 of a hundred.
	even = {
		pick = function(view, rng)
			local weights = {}
			for index, body in view.bodies do
				weights[index] = ({ 33, 18, 13, 36 })[body + 1]
			end
			return view.bodies[rng:Weighted(weights)]
		end,
		off = { 0.2, 0.9 },
	},
	-- As large as it can, then the next one down, and up again.
	proud = {
		pick = function(view)
			return if view.last == view.most then math.max(0, view.most - 1) else view.most
		end,
		off = { 0.3, 1 },
	},
	-- Hides as a kitten after everything else.
	shy = {
		pick = function(view)
			return if view.last ~= 0 then 0 else nil
		end,
		off = { 0.3, 1 },
	},
	-- Up the stairs step by step, and with one leap down again.
	stairs = {
		pick = function(view)
			return if view.last >= view.most then 0 else view.last + 1
		end,
		off = { 0.3, 1 },
	},
	-- Smallest, largest, smallest.
	seesaw = {
		pick = function(view)
			return if view.last <= view.most / 2 then view.most else 0
		end,
		off = { 0.3, 1 },
	},
	-- Wants to be what you were.
	copycat = {
		pick = function(view)
			return if view.mine >= 0 then view.mine else nil
		end,
		off = { 0.2, 0.9 },
	},
	-- Becomes what would have beaten you.
	stubborn = {
		pick = function(view)
			return if view.mine >= 0 then BEATEN_BY[view.mine] else nil
		end,
		off = { 0.2, 0.9 },
	},
	-- Three bodies in the same order, round and round.
	dancer = { pick = script({ 1, 0, 2 }), off = { 0.1, 0.6 } },
	-- No plan at all.
	silly = {
		pick = function()
			return nil
		end,
		off = { 0, 1 },
	},
}

local WILD = { "proud", "shy", "stairs", "seesaw", "copycat", "stubborn", "dancer", "silly" }

local Brains = { Rows = Rows, WILD = WILD }

function Brains.of(line: string): string
	return WILD[Rng.hash(line) % #WILD + 1]
end

function Brains.pick(name: string, view: View, rng: any): number
	local body = (Rows[name] or Rows.even).pick(view, rng)
	if body and table.find(view.bodies, body) then
		return body
	end
	return view.bodies[rng:Int(1, #view.bodies)]
end

function Brains.off(name: string, rng: any): number
	local range = (Rows[name] or Rows.even).off
	return range[1] + (range[2] - range[1]) * rng:Next()
end

return Brains
