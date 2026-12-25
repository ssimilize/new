--!strict
--[[
	Snore organ: four monsters of the land lie asleep in a half circle and snore one after the other in a tune of eight beats. The size of a
	sleeper is its pitch. The stump before each shows the size it should have. The lights in the four are exactly enough: to give one more,
	one has to be taken out of another first.

		Organ.make(seed, land) -> { lines, forms, start = { size }, wanted = { size }, tune = { n }, par }
		    start and wanted hold the same number of lights; par = the fewest slides = how many are wrong (3 or 4)
		Organ.wrong(plan, sizes) -> how many of them are not as wanted
		Organ.beat(plan, time) -> n, i, share      which sleeper snores (1..4), in which beat of the tune (1..8), how far it is
		Organ.spot(n) -> right, ahead              where sleeper n lies, in the frame of the place
		Organ.stump(n) -> right, ahead             where the stump before it stands
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rng = require(ReplicatedStorage.Packages.Rng)

local Organ = {}

Organ.MANY = 4
Organ.BEAT = 0.55 -- seconds
Organ.BEATS = 8
Organ.REST = 1 -- seconds nobody touches one before it counts
Organ.FAR = 36 -- studs from the middle to a sleeper; its head looks to the middle
Organ.NEAR = 19 -- studs from the middle to a stump
Organ.PAID = 90 -- studs: so near one has helped
Organ.BUBBLE = { 3, 6, 9.5 } -- studs across by size: the bubble painted on the stump and the one out of its nose are the same
local LIES = { -75, -26, 26, 75 } -- degrees from straight back
local STANDS = { -68, -31, 31, 68 }

-- Every pair of "as it lies" and "as it should" with the same lights, three or four of them wrong, at most two houses and two pitches.
local PAIRS: { { { number } } } = {}
do
	local all = {}
	for code = 0, 3 ^ Organ.MANY - 1 do
		local sizes, lights, houses, seen, kinds = {}, 0, 0, {}, 0
		for n = 1, Organ.MANY do
			local size = math.floor(code / 3 ^ (n - 1)) % 3
			sizes[n] = size
			lights += Big.cost(size)
			houses += if size == 2 then 1 else 0
			if not seen[size] then
				seen[size], kinds = true, kinds + 1
			end
		end
		if houses <= 2 then
			table.insert(all, { sizes = sizes, lights = lights, kinds = kinds })
		end
	end
	for _, wanted in all do
		for _, start in if wanted.kinds >= 2 then all else {} do
			local wrong = 0
			for n = 1, Organ.MANY do
				wrong += if start.sizes[n] ~= wanted.sizes[n] then 1 else 0
			end
			if start.lights == wanted.lights and wrong >= 3 then
				table.insert(PAIRS, { start.sizes, wanted.sizes })
			end
		end
	end
end

local function shuffle(rng: any, list: { any }): { any }
	for n = #list, 2, -1 do
		local m = 1 + math.floor(rng:Next() * n)
		list[n], list[m] = list[m], list[n]
	end
	return list
end

-- Eight beats, each voice twice, never the same one twice in a row (also not over the seam of the loop).
local function tune(rng: any): { number }
	local first = shuffle(rng, { 1, 2, 3, 4 })
	for _ = 1, 40 do
		local second = shuffle(rng, { 1, 2, 3, 4 })
		if second[1] ~= first[4] and second[4] ~= first[1] then
			return { first[1], first[2], first[3], first[4], second[1], second[2], second[3], second[4] }
		end
	end
	return { first[1], first[2], first[3], first[4], first[1], first[2], first[3], first[4] }
end

function Organ.wrong(plan: any, sizes: { number }): number
	local wrong = 0
	for n = 1, Organ.MANY do
		wrong += if sizes[n] ~= plan.wanted[n] then 1 else 0
	end
	return wrong
end

function Organ.make(seed: number, land: string): any
	local rng = Rng.new(seed)
	local at_home = {}
	for _, line in Lines.List do
		if line.world == land then
			table.insert(at_home, line.id)
		end
	end
	local lines = shuffle(rng, at_home)
	local pair = PAIRS[1 + math.floor(rng:Next() * #PAIRS)]
	local plan =
		{ lines = {}, forms = {}, start = table.clone(pair[1]), wanted = table.clone(pair[2]) } :: any
	for n = 1, Organ.MANY do
		plan.lines[n] = lines[(n - 1) % #lines + 1]
		plan.forms[n] = 1 + math.floor(rng:Next() * 3)
	end
	plan.tune = tune(rng)
	plan.par = Organ.wrong(plan, plan.start)
	return plan
end

function Organ.beat(plan: any, time: number): (number, number, number)
	local at = time / Organ.BEAT
	local i = math.floor(at) % Organ.BEATS + 1
	return plan.tune[i], i, at % 1
end

local function around(degrees: number, far: number): (number, number)
	local a = math.rad(degrees)
	return math.sin(a) * far, -math.cos(a) * far
end

function Organ.spot(n: number): (number, number)
	return around(LIES[n], Organ.FAR)
end

function Organ.stump(n: number): (number, number)
	return around(STANDS[n], Organ.NEAR)
end

return Organ
