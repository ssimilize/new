--[[
	Habits: how the champions of Plush Hills and Jelly Lagoon choose, as rows of systems/ring Brains. Each can be said in one sentence
	(design/wild/lands), and each is to be found out by watching: none of them looks at the answer.

	A brain gets one look at every beat; what it must remember of this fight it keeps with the fight's own dice.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Brains = require(ReplicatedStorage.Systems.Ring.Brains)

type Any = any

local notes: { [Any]: Any } = setmetatable({}, { __mode = "k" }) :: any

-- Kitten beats house and hill, everybody else beats whoever is smaller.
local function beats(a: number, b: number): boolean
	if a == b or a < 0 or b < 0 then
		return false
	elseif a == 0 then
		return b >= 2
	elseif b == 0 then
		return a == 1
	end
	return a > b
end

local function recall(view: Any, rng: Any): Any
	local note = notes[rng]
	if not note then
		note = { hits = 0 }
		notes[rng] = note
	end
	note.hits += if view.hit then 1 else 0
	return note
end

local function other(view: Any, rng: Any, but: number?): number?
	local list = {}
	for _, body in view.bodies do
		if body ~= but then
			table.insert(list, body)
		end
	end
	return if #list > 0 then list[rng:Int(1, #list)] else nil
end

local Habits: { [string]: Any } = {
	-- Mister Hold: the body with which he has hit you comes back two beats later. He holds on to what was nice.
	holds = {
		pick = function(view, rng)
			local note = recall(view, rng)
			local due = note.due
			note.due = if beats(view.last, view.mine) then view.last else nil
			return if due then due else other(view, rng)
		end,
		off = { 0.2, 0.9 },
	},
	-- Professor Darn: of every three bodies the first and the third are the same. Socks come in pairs.
	socks = {
		pick = function(view, rng)
			local note, n = recall(view, rng), (view.beat - 1) % 3
			if n == 0 then
				note.sock = other(view, rng)
				return note.sock
			end
			return if n == 1 then other(view, rng, note.sock) else note.sock
		end,
		off = { 0.2, 0.9 },
	},
	-- Sir Thimble: his courage grows with every star you give him: kitten and horse, horse and house, house and hill.
	courage = {
		pick = function(view, rng)
			local low = math.min(recall(view, rng).hits, 2, math.max(0, view.most - 1))
			return low + rng:Int(0, 1)
		end,
		off = { 0.2, 0.9 },
	},
	-- Moo: kittens cannot swim, says the ring. House, horse, house; when it has burst she is a kitten every second beat.
	swims = {
		pick = function(view, rng)
			local note = recall(view, rng)
			if note.hits >= 2 then
				note.dives = not note.dives
				return if note.dives then 0 else 2
			end
			return if view.last == 2 then 1 else 2
		end,
		off = { 0.2, 0.9 },
	},
	-- Custard: hit, he is a kitten; whoever he has hit sees him one size larger.
	nerves = {
		pick = function(view, rng)
			if view.hit then
				return 0
			elseif beats(view.last, view.mine) then
				return math.min(view.last + 1, view.most)
			end
			return other(view, rng)
		end,
		off = { 0.2, 0.9 },
	},
	-- Pulpino: three balls fly round, horse, house, kitten, one a beat; whenever he is hit he juggles the other way round.
	juggles = {
		pick = function(view, rng)
			local way = if recall(view, rng).hits % 2 == 0 then 1 else -1
			return if view.last < 0 then 1 else (view.last + way) % 3
		end,
		off = { 0, 0.5 },
	},
}

for name, row in Habits do
	Brains.Rows[name] = row
end

return Habits
