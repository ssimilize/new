--!strict
--[[
	A mouse hole that leads through (place.through = "belly" | "lining" | "straw"): in here, out far away (place.out). Instead of three
	rooms one long warm tunnel, and its walls are alive: with every breath rolls lean in from both sides until they touch. A kitten waits
	in the hollow between two of them and runs when they part. Whoever becomes a horse in there tickles, and for a while all stands open.

		belly    all of them at once: one waits, and gets past two with one breath
		lining   every other one at a time: one waits in each hollow
		straw    a gulp runs along it, as fast as a kitten: whoever starts with it runs through in one go

		Through.FOLDS = { { from, to } }                studs ahead (Kinds/Hole); between them are the hollows
		Through.lean(kind, fold, time) -> 0..1          how far the rolls of this fold are in
		Through.clear(kind, fold, time) -> boolean      a kitten who starts now from the hollow before it gets through
		Through.wide(lean) -> studs                     from the middle to the roll
		Through.fold(z) -> n | nil                      the fold in which that is
		Through.hollow(n) -> studs                      the middle of the hollow before fold n + 1; 0 = where she lands
		Through.near(z) -> studs                        the middle of the nearest hollow
		Through.lost(seed) -> { recipe, scale, x, z }   what somebody has lost in there today
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Through = {}

local FOLDS = { { 20, 33 }, { 43, 56 }, { 66, 79 }, { 89, 102 } }
Through.FOLDS = FOLDS
Through.LONG = 140 -- studs of tunnel
Through.END = 128 -- who is that far is out
Through.BREATH = 5.2 -- seconds
Through.SHUT = 0.5 -- so far in, and nobody gets through any more
Through.TICKLE, Through.AGAIN = 5, 16 -- seconds it stands open, seconds until it tickles once more
Through.BEAT = 1.15 -- seconds from heartbeat to heartbeat
Through.NEAR = 4.5 -- studs: she has found it
Through.RUN = 1.4 -- seconds a kitten needs from hollow to hollow
local OPEN = 0.54 -- of a breath
local LAG = 0.245 -- of a breath, from fold to fold

-- recipe and scale: each about as long as a kitten is high, or twice that
local LOST: { { any } } = {
	{ "toon/lost_key", 0.24 },
	{ "toon/lost_button", 0.11 },
	{ "toon/lost_thimble", 0.18 },
	{ "toon/lost_spool", 0.1 },
	{ "toon/lost_boot", 0.26 },
	{ "toon/duck", 0.5 },
}
Through.LOST = LOST

function Through.lean(kind: string, fold: number, time: number): number
	local late = if kind == "straw" then fold * LAG elseif kind == "lining" then (fold % 2) / 2 else 0
	local t = (time / Through.BREATH - late) % 1
	if t < OPEN then
		return 0
	end
	-- in, a moment together, out again
	local u = (t - OPEN) / (1 - OPEN)
	local s = math.clamp(math.min(u / 0.35, (1 - u) / 0.3), 0, 1)
	return s * s * (3 - 2 * s)
end

function Through.clear(kind: string, fold: number, time: number): boolean
	return Through.lean(kind, fold, time) == 0 and Through.lean(kind, fold, time + Through.RUN) == 0
end

function Through.wide(lean: number): number
	return 8.5 - 7.6 * lean
end

function Through.fold(z: number): number?
	for n, row in FOLDS do
		if z > row[1] and z < row[2] then
			return n
		end
	end
	return nil
end

function Through.hollow(n: number): number
	return if n == 0
		then 13
		elseif n >= #FOLDS then FOLDS[#FOLDS][2] + 5
		else (FOLDS[n][2] + FOLDS[n + 1][1]) / 2
end

function Through.near(z: number): number
	local best = Through.hollow(0)
	for n = 1, #FOLDS do
		local at = Through.hollow(n)
		if math.abs(at - z) < math.abs(best - z) then
			best = at
		end
	end
	return best
end

function Through.lost(seed: number): any
	local rng = Rng.new(seed)
	local what = LOST[1 + math.floor(rng:Next() * #LOST)]
	return {
		recipe = what[1],
		scale = what[2],
		x = if rng:Chance(0.5) then 6 else -6,
		z = Through.hollow(1 + math.floor(rng:Next() * (#FOLDS - 1))),
	}
end

return Through
