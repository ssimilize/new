--!strict
--[[
	Two at once: two prints, and in both somebody has to stand at the same time. What they want changes, and then small and large change
	places. One alone sets a friend down in one print and rides into the other; two players take one each.

	zip    (Plush) the thread in the teeth wants a kitten that pulls it out, the tongue somebody strong; then the other way round
	turnip (Toon) the easy one, two lights each: both pull at the leaves, now and then one digs as a kitten; it flies out, and they with it
	mould  (Jelly) a pudding slides about on a tray; whoever stands on its handles weighs what the size weighs, and it has to be level

		Pair.make(seed, kind) -> { { a, b } }       the sizes the two prints ask for, one step after the other
		Pair.spots(kind) -> { { x, z, reach } }     in the frame of the place
		Pair.state(kind, want, a, b) -> right, here, lean       a, b = the sizes that stand there; here = both prints are taken;
		                                            lean = lights too many on the first handle (mould), else 0
		Pair.load(want) -> lights                   how much the pudding weighs on the second handle
	now = { seed, n = step, a, b = somebody is right there, lean, at = since when both are right | false, flop = how often it fell off }
]]
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Pair = {}

Pair.HOLD = { zip = 1.8, mould = 1.6, turnip = 1.1 } -- seconds both have to stand right
Pair.LATE = 9 -- seconds both stand there and it is wrong: the pudding slides off (nothing is lost but the third flag)
Pair.SHORT = 2 -- steps of the second pudding of a day
local STEPS = 4
local SPOTS = {
	zip = { { x = -7, z = 17, reach = 8 }, { x = 33, z = 0, reach = 10 } },
	turnip = { { x = -19, z = 5, reach = 9 }, { x = 19, z = 5, reach = 9 } },
	mould = { { x = -25, z = 0, reach = 9 }, { x = 25, z = 0, reach = 9 } },
}

function Pair.spots(kind: string): any
	return (SPOTS :: any)[kind]
end

function Pair.make(seed: number, kind: string): { { number } }
	local rng, steps = Rng.new(seed), {}
	if kind == "zip" then
		for n = 1, STEPS - 1 do
			steps[n] = if n % 2 == 1 then { 0, 2 } else { 2, 0 }
		end
		return steps
	end
	if kind == "turnip" then
		-- first together, then one of them digs, and together again
		return { { 1, 1 }, if rng:Chance(0.5) then { 0, 1 } else { 1, 0 }, { 1, 1 } }
	end
	-- a newcomer with three lights can hold each of them
	local ways = { { 2, 0 }, { 0, 2 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }
	local last = #ways -- it never begins in the middle
	for n = 1, STEPS do
		local way
		repeat
			way = 1 + math.floor(rng:Next() * #ways)
		until way ~= last
		steps[n], last = ways[way], way
	end
	return steps
end

function Pair.load(want: { number }): number
	return Big.cost(want[1]) - Big.cost(want[2])
end

local function weigh(sizes: { number }): number
	local sum = 0
	for _, size in sizes do
		sum += Big.cost(size)
	end
	return sum
end

-- The strong one may be stronger than asked, the small one not larger.
local function does(want: number, sizes: { number }): boolean
	for _, size in sizes do
		if if want == 0 then size == 0 else size >= want then
			return true
		end
	end
	return false
end

function Pair.state(
	kind: string,
	want: { number },
	a: { number },
	b: { number }
): (boolean, boolean, number, boolean, boolean)
	local here = #a > 0 and #b > 0
	if kind ~= "mould" then
		local one, two = does(want[1], a), does(want[2], b)
		return one and two, here, 0, one, two
	end
	local left, right = weigh(a), weigh(b)
	local lean = left - right - Pair.load(want)
	local level = lean == 0 and here and left + right > 0 -- two kittens weigh nothing
	return level, here, lean, level or table.find(a, want[1]) ~= nil, level or table.find(b, want[2]) ~= nil
end

return Pair
