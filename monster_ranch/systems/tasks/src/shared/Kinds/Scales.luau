--!strict
--[[
	Honest scales: a plank over a stone. On the left the customer has laid down so many lights, on the right lie things that weigh what
	their size weighs (0, 1, 3). Level is right.

		Scales.make(seed, shy?) -> { want, things = { { recipe, high, natural } }, bird }
		    shy = true: instead of golden balls somebody sits there (way "plank"): big = { size, size }, first the one, once it is level the other
		Scales.weigh(sizes) -> lights        Scales.tilt(want, right) -> radians, + = the left side is down
		Scales.pack(sizes) -> { x }          where the things stand from the stone, so that they never push into each other
	bird: when it is level for the first time, a bird sits down on the customer's side.
]]
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Scales = {}

Scales.LONG = 40 -- studs from the stone to an end
Scales.HOLD = 1.2 -- seconds it has to stay level
Scales.TRUST = 2.4 -- the same for somebody shy
Scales.THINGS = {
	{ "toon/food_apple", 2.4 },
	{ "toon/food_honey", 2.4 },
	{ "toon/food_carrot", 2.45 },
	{ "toon/task_crumb", 8 },
	{ "toon/task_glowcap", 8 },
}

function Scales.weigh(sizes: { number }): number
	local sum = 0
	for _, size in sizes do
		sum += Big.cost(size)
	end
	return sum
end

function Scales.make(seed: number, shy: boolean?): any
	local rng = Rng.new(seed)
	local recipes = rng:Shuffle(table.clone(Scales.THINGS))
	local things, sizes = {}, {}
	for n = 1, 3 do
		local natural = if n == 1 then 1 else math.floor(rng:Next() * 2)
		sizes[n] = natural
		things[n] = { recipe = recipes[n][1], high = recipes[n][2], natural = natural }
	end
	local bird, has = rng:Chance(0.4), Scales.weigh(sizes)
	if shy then
		local first = if has == Big.cost(1) or has ~= Big.cost(2) and rng:Chance(0.5) then 2 else 1
		return { want = Big.cost(first), things = things, bird = false, big = { first, 3 - first } }
	end
	local want
	repeat
		want = 2 + math.floor(rng:Next() * 4)
	until want ~= has -- 2 to 5, with the bird 6: all of it can be laid with three things
	return { want = want, things = things, bird = bird }
end

function Scales.tilt(want: number, right: number): number
	return math.clamp((want - right) * 0.055, -0.2, 0.2)
end

function Scales.pack(sizes: { number }): { number }
	local list, x = {}, 7
	for n, size in sizes do
		local wide = Big.SIZES[size + 1].studs * 0.8 + 1.5
		list[n] = x + wide / 2
		x += wide
	end
	return list
end

return Scales
