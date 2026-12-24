--!strict
--[[
	Copy the rocks: three rocks, as high as a kitten, a horse and a house, sing a row of sizes. One gives it back with one's own body.

		Copy.row(seed, round, top) -> { size }        never the same twice in a row, so every pop is one note; top = the largest of them
		Copy.note(round, since, time) -> n, share     which note they sing at that time (0 = not yet, or done) and how far it is
		Copy.over(round, since) -> time               from then on it is my turn
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Copy = {}

Copy.LONG = { 3, 4, 5, 6 } -- notes of each round
Copy.BEAT = { 0.85, 0.75, 0.66, 0.58 } -- seconds of a note
Copy.LEAD = 1.1 -- seconds before the first: she has to look up
Copy.WAIT = 5 -- seconds after which they sing it once more
Copy.FAR = 70 -- studs: who goes so far has had enough

function Copy.row(seed: number, round: number, top: number): { number }
	local rng = Rng.new(seed + round * 7919)
	local row, last = {}, 1 -- she comes as a horse, so the first is another one
	for n = 1, Copy.LONG[round] do
		last = (last + 1 + math.floor(rng:Next() * top)) % (top + 1)
		row[n] = last
	end
	return row
end

function Copy.over(round: number, since: number): number
	return since + Copy.LEAD + Copy.LONG[round] * Copy.BEAT[round]
end

function Copy.note(round: number, since: number, time: number): (number, number)
	local at = (time - since - Copy.LEAD) / Copy.BEAT[round]
	if at < 0 or at >= Copy.LONG[round] then
		return 0, 0
	end
	return math.floor(at) + 1, at % 1
end

return Copy
