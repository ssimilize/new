--!strict
--[[
	The lamps that go out: a ring of them in the shade, low ones under a leaf, where only a kitten gets, and high ones on a stalk that want
	somebody tall. A touch lights one, and it burns only a while. All of them at once, and it gets a round brighter: one lamp more. So the
	way counts: which first, and as whom do I run there?

		Lamps.make(seed) -> { lamps = { { x, z, high } } }      all there can be; round n uses the first Lamps.count(n). x, z from the middle
		Lamps.count(round) -> n        Lamps.burns(round) -> seconds
		Lamps.touch(lamp, size, far) -> boolean       somebody of this size, so far from it, lights it
		Lamps.way(lamps, list, from?) -> { n }, seconds      the quickest order for these lamps, as a horse to the high ones and a kitten to
		                              the low ones, a change of size in between; from = { x, z, size } or nil: from the first one on
	now = { seed, round, lit = { [n] = when | false }, glad = when the round before was done, who }
]]
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Lamps = {}

Lamps.ROUNDS = 3
Lamps.WIDE = 21 -- studs from the middle
Lamps.REST = 1.2 -- seconds between two rounds
local COUNT = { 3, 4, 5 }
local BURNS = { 6, 6.5, 7.5 } -- a child on a phone, not a champion
local CHANGE = 0.45 -- seconds a change of size costs a quick hand
local SPARE = 0.8 -- seconds the best way leaves over in every round

function Lamps.count(round: number): number
	return COUNT[math.min(round, #COUNT)]
end

function Lamps.burns(round: number): number
	return BURNS[math.min(round, #BURNS)]
end

function Lamps.touch(lamp: any, size: number, far: number): boolean
	if lamp.high then
		return size > 0 and far < 4 + size * 3
	end
	return size == 0 and far < 4
end

local function leg(from: any, lamp: any): number
	local size = if lamp.high then 1 else 0
	local far = math.sqrt((from.x - lamp.x) ^ 2 + (from.z - lamp.z) ^ 2)
	local run = math.max(0, far - (if lamp.high then 6 else 3)) / Big.SIZES[size + 1].speed
	return run + 0.2 + (if from.size ~= size then CHANGE else 0)
end

function Lamps.way(lamps: { any }, list: { number }, from: any): ({ number }, number)
	local best, least = {}, math.huge
	local way, used = {}, {}
	local function go(here: any, time: number)
		if time >= least then
			return
		elseif #way == #list then
			best, least = table.clone(way), time
			return
		end
		for _, n in list do
			if not used[n] then
				local lamp = lamps[n]
				used[n] = true
				table.insert(way, n)
				go(
					{ x = lamp.x, z = lamp.z, size = if lamp.high then 1 else 0 },
					time + (if here then leg(here, lamp) else 0)
				)
				table.remove(way)
				used[n] = nil
			end
		end
	end
	go(from, 0)
	return best, least
end

local function lay(rng: any): { any }
	local turn, places = rng:Next() * math.pi * 2, {}
	for n = 1, 5 do
		local a = turn + n * 2 * math.pi / 5 + (rng:Next() - 0.5) * 0.4
		local r = Lamps.WIDE * (0.78 + 0.22 * rng:Next())
		places[n] = { x = math.sin(a) * r, z = math.cos(a) * r }
	end
	rng:Shuffle(places)
	local high = rng:Next() < 0.5
	local lamps = {}
	for n, place in places do
		-- the first two are never alike; after that as it comes, but not four of one kind
		if n <= 2 then
			high = not high
		else
			high = rng:Next() < 0.5
		end
		lamps[n] = { x = place.x, z = place.z, high = high }
	end
	if lamps[3].high == lamps[4].high and lamps[4].high == lamps[5].high then
		lamps[5].high = not lamps[5].high
	end
	return lamps
end

local made: { [number]: any } = {} -- the last few: it is asked for five times a second
local many = 0

-- Never a ring nobody could keep alight.
function Lamps.make(seed: number): any
	if made[seed] then
		return made[seed]
	end
	local rng = Rng.new(seed)
	local lamps
	for _ = 1, 40 do
		lamps = lay(rng)
		local fair, list = true, {}
		for n = 1, #lamps do
			table.insert(list, n)
			for round = 1, Lamps.ROUNDS do
				if n == Lamps.count(round) then
					local _, time = Lamps.way(lamps, list)
					fair = fair and time <= Lamps.burns(round) - SPARE
				end
			end
		end
		if fair then
			break
		end
	end
	if many >= 24 then
		table.clear(made)
		many = 0
	end
	many += 1
	made[seed] = { lamps = lamps }
	return made[seed]
end

return Lamps
