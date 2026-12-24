--!strict
--[[
	The snorer: somebody as large as a house sleeps on the path, and with every breath a bubble grows out of its nose, over whoever stands
	there small. Whoever grows inside while it is as wide as it gets bursts it with a bang, and the sleeper has heard something.
	Too soon, and it only says pff; too late, and one is sneezed away. Some breaths falter on the way: that was not it yet.

		Bubble.make(seed) -> { line, breaths = { { up, falter?, top } } }      top = 1 a bubble for a horse, 2 for a house: the larger, the louder
		Bubble.breath(plan, n) -> the n-th breath, they come round again
		Bubble.at(plan, n, loud, age) -> wide 0..1, phase = "rest" "up" "full" "over"       age = seconds since this breath began
		Bubble.full(plan, n, loud) -> from, to      the seconds of this breath in which it is as wide as it gets: shorter the less deep it sleeps
		Bubble.bang(breath, size) -> 1 or 2         how loud it is
	now = { seed, n, since, loud, ends = false | { at, what = "bang" "pff" "sneeze", loud } , who }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Bubble = {}

Bubble.NOSE = 17 -- studs in front of the middle of the sleeper
Bubble.REACH = 7 -- so near to it one stands in the bubble
Bubble.WAKES = 4 -- so much noise and it is awake
Bubble.REST = 0.7 -- seconds between two breaths
Bubble.AFTER = 1.5 -- and after something has happened
local HOLD = { 1.3, 1.1, 0.95, 0.8 }
local LINES = { "gulperling", "jellow", "bubblin", "mudpuff" }

function Bubble.make(seed: number): any
	local rng = Rng.new(seed)
	local breaths, faltered = {}, false
	for n = 1, 8 do
		local falter = n > 1 and not faltered and rng:Next() < 0.45
		faltered = falter
		breaths[n] = {
			up = 1.3 + rng:Next() * 1.7,
			falter = if falter then 0.5 + rng:Next() * 0.25 else nil,
			top = if n > 1 and rng:Next() < 0.4 then 2 else 1,
		}
	end
	return { line = LINES[1 + math.floor(rng:Next() * #LINES)], breaths = breaths }
end

function Bubble.breath(plan: any, n: number): any
	return plan.breaths[(n - 1) % #plan.breaths + 1]
end

local FALTER = 0.9 -- seconds a breath loses when it falters

function Bubble.full(plan: any, n: number, loud: number): (number, number)
	local breath = Bubble.breath(plan, n)
	local from = Bubble.REST + breath.up + (if breath.falter then FALTER else 0)
	return from, from + HOLD[math.min(loud, #HOLD - 1) + 1]
end

function Bubble.at(plan: any, n: number, loud: number, age: number): (number, string)
	local breath = Bubble.breath(plan, n)
	local from, to = Bubble.full(plan, n, loud)
	local t = age - Bubble.REST
	if t <= 0 then
		return 0, "rest"
	elseif age >= to then
		return 1, "over"
	elseif age >= from then
		return 1, "full"
	elseif not breath.falter then
		return 0.9 * t / breath.up, "up"
	end
	-- up to where it falters, half back, then all the way
	local first = breath.up * breath.falter
	if t < first then
		return 0.9 * t / breath.up, "up"
	elseif t < first + FALTER then
		return 0.9 * breath.falter * (1 - 0.45 * math.sin((t - first) / FALTER * math.pi)), "up"
	end
	return 0.9 * (t - FALTER) / breath.up, "up"
end

function Bubble.bang(breath: any, size: number): number
	return math.min(size, breath.top)
end

return Bubble
