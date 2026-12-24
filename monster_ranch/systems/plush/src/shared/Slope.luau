--!strict
--[[
	Slope: the game is over. She sits up, pulls the quilt tight, and for three minutes it is one long slope from her lap over the whole land down
	to the meadow of Toon. Whoever steps on it is pulled up by a fold, sits down on what is lying about, and sledges. At every seam of
	the quilt it throws her; whoever taps just before it flies.

	  Slope.up(round, now) -> 0..1                      how far the quilt is up; 0 = there is none (round: shared/Seek)
	  Slope.open(round, now) -> boolean                 may somebody begin: she must be down before it falls
	  Slope.line(x) -> y                                the quilt at its full height, x on the page, y in the world
	  Slope.top(up, x, z, floor) -> y | nil             what one stands on there
	  Slope.over(up, x, z, Land) -> top, under          the same in the world, for Land:RegisterTop. While it rises it lifts everybody; then one
	                                                    rides through below it
	  run = { began, size, from = x, lane, kind, hops = { [k<n>] = true } }
	  Slope.lane(z, runs) -> n                          the nearest of the tracks that is free
	  Slope.long(run) -> pulled, all                    seconds
	  Slope.at(run, t) -> x, y, hop, turn               hop = studs over the quilt; turn: 0 looks up to her, 1 looks down
	  Slope.crest(size, n) -> t                         seconds from her lap to seam n
	  Slope.tap(run, t) -> n | nil                      a finger at this time: this seam throws her high
]]

local Config = require(script.Parent.Config)
local Seek = require(script.Parent.Seek)
local SLOPE = Config.SLOPE

local Slope = {}

type Run = {
	began: number,
	size: number,
	from: number,
	lane: number,
	kind: number,
	hops: { [string]: boolean },
}

local TOP, FOOT = SLOPE.top, SLOPE.foot
local LONG = FOOT.x - TOP.x

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Slope.up(round: any, now: number): number
	if not round then
		return 0
	end
	local phase, into, left = Seek.phase(round, now)
	if phase ~= "slope" then
		return 0
	end
	return math.min(smooth(into / SLOPE.rises), smooth(left / SLOPE.falls))
end

function Slope.open(round: any, now: number): boolean
	if not round then
		return false
	end
	local phase, into, left = Seek.phase(round, now)
	return phase == "slope" and into > SLOPE.rises and left > SLOPE.last
end

function Slope.line(x: number): number
	local y = TOP.up + (FOOT.up - TOP.up) * (x - TOP.x) / LONG
	for _, seam in SLOPE.seams do
		local off = math.abs(x - seam) / SLOPE.fold
		if off < 1 then
			y += SLOPE.bulge * math.cos(off * math.pi / 2) ^ 2
		end
	end
	return y
end

function Slope.top(up: number, x: number, z: number, floor: number): number?
	if up <= 0 or x < TOP.x or x > FOOT.x or math.abs(z) > SLOPE.wide / 2 then
		return nil
	end
	local y = Slope.line(x)
	return if y > floor then floor + (y - floor) * up else nil
end

function Slope.over(up: number, wx: number, wz: number, Land: any): (number?, number?)
	if up <= 0 then
		return nil, nil
	end
	local floor = Land:Floor(wx, wz)
	local top = Slope.top(up, wx - Config.LAND.x, wz - Config.LAND.z, floor)
	return top, if top and up >= 1 and top - floor > SLOPE.air then top - SLOPE.air else nil
end

function Slope.lane(z: number, runs: { [any]: Run }): number
	local best, least = 1, math.huge
	for n, middle in SLOPE.lanes do
		local cost = math.abs(z - middle)
		for _, run in runs do
			cost += if run.lane == n then 40 else 0
		end
		if cost < least then
			best, least = n, cost
		end
	end
	return best
end

-- Down she gets faster and faster, up to what her weight is good for.
local function slid(size: number, t: number): number
	local fast, slow = SLOPE.speed[size + 1], SLOPE.slow
	return fast * (t - slow * (1 - math.exp(-t / slow)))
end

local function after(size: number, studs: number): number
	local low, high = 0, 60
	for _ = 1, 30 do
		local middle = (low + high) / 2
		if slid(size, middle) < studs then
			low = middle
		else
			high = middle
		end
	end
	return high
end

local crests: { [number]: { number } } = {}
local ends: { [number]: number } = {}
for size = 0, 2 do
	crests[size] = {}
	for n, seam in SLOPE.seams do
		crests[size][n] = after(size, seam - TOP.x)
	end
	ends[size] = after(size, LONG)
end

function Slope.crest(size: number, n: number): number
	return crests[size][n]
end

function Slope.long(run: Run): (number, number)
	local pulled = math.max((run.from - TOP.x) / SLOPE.pull, SLOPE.least)
	return pulled, pulled + SLOPE.sits + ends[run.size]
end

function Slope.at(run: Run, t: number): (number, number, number, number)
	local pulled = Slope.long(run)
	if t < pulled + SLOPE.sits then
		local x = run.from + (TOP.x - run.from) * smooth(t / pulled)
		return x, Slope.line(x), 0, smooth((t - pulled) / SLOPE.sits)
	end
	local down = t - pulled - SLOPE.sits
	local x = math.min(TOP.x + slid(run.size, down), FOOT.x)
	local hop = 0
	for n, crest in crests[run.size] do
		local throw = if run.hops["k" .. n] then SLOPE.high else SLOPE.low
		local share = (down - crest) / throw.seconds[run.size + 1]
		if share > 0 and share < 1 then
			hop = math.max(hop, throw.studs[run.size + 1] * 4 * share * (1 - share))
		end
	end
	return x, Slope.line(x), hop, 1
end

function Slope.tap(run: Run, t: number): number?
	local pulled = Slope.long(run)
	local down = t - pulled - SLOPE.sits
	for n, crest in crests[run.size] do
		if down > crest - SLOPE.early and down < crest + SLOPE.late then
			return n
		end
	end
	return nil
end

return Slope
