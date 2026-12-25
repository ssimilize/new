--!strict
--[[
	Brains: how the other one chooses. Each is a habit that a player can find out by watching; none of them looks at the answer.
	A new one is a new row.

		Brains.pick(name, view, rng) -> body
	    view = { bodies = what it may become, last = the body it has (-1: none), most = the largest it can still have,
	             beat = its how manieth change, mine = the body its (first) opponent had in the last beat, or -1,
	             hit = it got a star just now, up = the last step of its size was upwards, habit = of whom it plays,
	             law = the name of the law over the ring }
		Brains.off(name, rng) -> how far beside the beat it is, 0 to 1: decides ties
		Brains.learn(habit, mine, its, body)     somebody chose this body, after that beat (-1, -1: the first one)
	    habit = 68 numbers: 17 rows of four bodies, the first for the first beat, then one for every pair of last bodies
		Brains.of(stuff) -> the habit of everybody made of this: who knows jelly knows all jelly ones
]]

local Answers: any = require(script.Parent.Answers)

export type View = {
	bodies: { number },
	last: number,
	most: number,
	beat: number,
	mine: number,
	hit: boolean?,
	up: boolean?,
	habit: { number }?,
	law: string?,
}
export type Brain = {
	pick: (View, any) -> number?, -- a body it may not have, or nil: a random one of those it may
	off: { number }, -- between these two
}

local BEATEN_BY = { [0] = 1, [1] = 2, [2] = 0, [3] = 0 } -- the smallest body that beats this one

local HALF = 64 -- a row of a habit over this is halved: what she did long ago fades

local function place(mine: number, its: number): number
	return if mine < 0 or its < 0 then 0 else (mine * 4 + its + 1) * 4
end

local function script(list: { number }): (View, any) -> number?
	return function(view)
		return list[(view.beat - 1) % #list + 1]
	end
end

local Rows: { [string]: Brain }
Rows = {
	-- The very first fight (NUMBERS 11): two surprises, a kitten beats a house and a horse catches a kitten. It never
	-- wins a tie.
	first = { pick = script({ 2, 0, 1, 0 }), off = { 2, 2 } },
	-- A champion: as often as a perfect player would, as the solver found it. Nobody beats this in the long run by
	-- guessing; what beats it are powers, traits and the tap.
	even = {
		pick = function(view, rng)
			local all = Answers.laws[view.law or ""] or Answers
			-- Where lights are used up it matters how large the other one can still be.
			local cup = all[10 * view.most + (view.over or 0)] or all[math.clamp(view.most, 2, 3)]
			if not cup then
				return nil
			end
			local its = math.min(view.mine, view.most)
			-- After equal sizes everything is open again, for both; under a law it may be another question all the same.
			local start = cup[-1] and cup[-1][-1]
			local row = if view.last == view.mine and all == Answers
				then start
				else (cup[view.last] or {})[its]
			row = row or cup[-1] and cup[-1][its] or start
			if not row then
				return nil
			end
			local weights, sum = {}, 0
			for index, body in view.bodies do
				weights[index] = row[body + 1]
				sum += weights[index]
			end
			return if sum > 0 then view.bodies[rng:Weighted(weights)] else nil
		end,
		off = { 0.2, 0.9 },
	},
	-- The champion of a land: the same, and one beat in five anything, so that it can be beaten.
	champion = {
		pick = function(view, rng)
			return if rng:Next() < 0.2 then nil else (Rows :: any).even.pick(view, rng)
		end,
		off = { 0.2, 0.9 },
	},
	-- Somebody who has gone: as she would, by what she has done after what (Ring:Habit).
	herself = {
		pick = function(view, rng)
			local from, weights, all = place(view.last, view.mine), {}, 0
			for index, body in view.bodies do
				weights[index] = (view.habit and view.habit[from + body + 1] or 0) + 0.25
				all += weights[index]
			end
			return if all > 0 then view.bodies[rng:Weighted(weights)] else nil
		end,
		off = { 0.2, 0.9 },
	},
	-- ─── The nine habits of wild ones (design/wild/RING.md 5, solver/wild.py) ───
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

local WILD: { [string]: string } = {
	ink = "sulker",
	jelly = "stairs",
	clay = "careful",
	plush = "copycat",
	foil = "giantkitten",
	paint = "answerer",
	film = "song",
	fluff = "hider",
	moon = "dreamer",
}
local HABITS = {}
for _, name in WILD do
	table.insert(HABITS, name)
end
table.sort(HABITS)

local Brains = { Rows = Rows, WILD = WILD, HABITS = HABITS }

function Brains.learn(habit: { number }, mine: number, its: number, body: number)
	local from = place(mine, its)
	habit[from + body + 1] += 1
	local all = habit[from + 1] + habit[from + 2] + habit[from + 3] + habit[from + 4]
	if all > HALF then
		for index = from + 1, from + 4 do
			habit[index] //= 2
		end
	end
end

function Brains.of(stuff: string): string
	return WILD[stuff] or "dreamer"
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
