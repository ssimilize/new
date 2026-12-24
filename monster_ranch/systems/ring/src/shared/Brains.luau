--!strict
--[[
	Brains: how the other one chooses. Each is a habit that a player can find out by watching; none of them looks at the answer.
	A new one is a new row.

		Brains.pick(name, view, rng) -> body
	    view = { bodies = what it may become, last = the body it has (-1: none), most = the largest it can still have,
	             beat = its how manieth change, mine = the body its (first) opponent had in the last beat, or -1,
	             hit = it got a star just now, up = the last step of its size was upwards }
		Brains.off(name, rng) -> how far beside the beat it is, 0 to 1: decides ties
		Brains.of(line) -> the habit of this family
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)
local Answers: any = require(script.Parent.Answers)

export type View = {
	bodies: { number },
	last: number,
	most: number,
	beat: number,
	mine: number,
	hit: boolean?,
	up: boolean?,
}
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
	-- A champion: as often as a perfect player would, as the solver found it. Nobody beats this in the long run by
	-- guessing; what beats it are powers, traits and the tap.
	even = {
		pick = function(view, rng)
			local cup = Answers[math.clamp(view.most, 2, 3)]
			local its = math.min(view.mine, view.most)
			-- After equal sizes everything is open again, for both.
			local row = if view.last == view.mine then cup[-1][-1] else (cup[view.last] or cup[-1])[its]
			local weights, all = {}, 0
			for index, body in view.bodies do
				weights[index] = row[body + 1]
				all += weights[index]
			end
			return if all > 0 then view.bodies[rng:Weighted(weights)] else nil
		end,
		off = { 0.2, 0.9 },
	},
	-- ─── The nine habits of wild ones (design/wild/solver/wild.py) ───
	-- Up and down, step by step.
	stairs = {
		pick = function(view)
			local up = view.last + 1
			return if view.last < view.most and (view.up or view.last == 0) then up else view.last - 1
		end,
		off = { 0.3, 1 },
	},
	-- After a big body always a kitten, after the kitten the biggest it has.
	giantkitten = {
		pick = function(view)
			return if view.last == 0 then view.most else 0
		end,
		off = { 0.3, 1 },
	},
	-- Takes the body you have just had.
	copycat = {
		pick = function(view)
			return if view.mine >= 0 then math.min(view.mine, view.most) else nil
		end,
		off = { 0.2, 0.9 },
	},
	-- Hit, it makes itself as big as it can; otherwise one smaller.
	sulker = {
		pick = function(view)
			return if view.hit then view.most else view.last - 1
		end,
		off = { 0.3, 1 },
	},
	-- Hit, it hides as a kitten; otherwise one bigger.
	hider = {
		pick = function(view)
			return if view.hit then 0 else view.last + 1
		end,
		off = { 0.3, 1 },
	},
	-- Only one step at a time, up or down as it likes.
	careful = {
		pick = function(view, rng)
			local to = view.last + (if rng:Next() < 0.5 then 1 else -1)
			return if to < 0 or to > view.most then 2 * view.last - to else to
		end,
		off = { 0.2, 0.9 },
	},
	-- The same three bodies again and again.
	song = {
		pick = function(view)
			return ({ view.most, 0, math.max(1, view.most - 1) })[(view.beat - 1) % 3 + 1]
		end,
		off = { 0.1, 0.6 },
	},
	-- Takes what would have beaten your last body.
	answerer = {
		pick = function(view)
			return if view.mine >= 0 then math.min(BEATEN_BY[view.mine], view.most) else nil
		end,
		off = { 0.2, 0.9 },
	},
	-- No plan at all.
	dreamer = {
		pick = function()
			return nil
		end,
		off = { 0, 1 },
	},

	-- ─── Rivals (systems/folk) ───
	-- Hides as a kitten after everything else.
	shy = {
		pick = function(view)
			return if view.last ~= 0 then 0 else nil
		end,
		off = { 0.3, 1 },
	},
	-- Every second beat a kitten, between them anything but a kitten.
	ducks = {
		pick = function(view, rng)
			if view.beat % 2 == 0 then
				return 0
			end
			local list = {}
			for _, body in view.bodies do
				if body > 0 then
					table.insert(list, body)
				end
			end
			return list[rng:Int(1, math.max(1, #list))]
		end,
		off = { 0.2, 0.9 },
	},
	-- Horse, house, kitten, to the minute.
	timetable = { pick = script({ 1, 2, 0 }), off = { 0, 0.4 } },
	-- The body neither of the two wore in the last beat; when both wore the same, the smallest other one.
	chairs = {
		pick = function(view)
			for body = 0, view.most do
				if body ~= view.last and body ~= view.mine then
					return body
				end
			end
			return nil
		end,
		off = { 0.2, 0.9 },
	},
}

Rows.stubborn = Rows.answerer

local WILD =
	{ "stairs", "giantkitten", "copycat", "sulker", "hider", "careful", "song", "answerer", "dreamer" }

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
