--!strict
--[[
	The cork: a giant sticks in a burrow, his bottom looks out and his legs paddle. He is thin while he breathes out: then one pulls. He is
	thick while he breathes in: then one lets go, or he pulls everybody back.

		Cork.make(seed) -> { breaths = { { out, into } }, total }      seconds of each; after the last one it begins anew
		Cork.at(plan, seconds) -> n, out, share      the n-th breath since the start; out = he is thin; share 0..1 of that half
		Cork.fat(plan, seconds) -> 0..1              how thick he is, for the eye
		Cork.slot(n) -> right, ahead                 where the n-th who pulls stands, in the frame of the place
		Cork.out(notches) -> studs                   so far he has come out
	Frame: the burrow lies at z = HILL, its opening looks to +z, whoever pulls stands at z = STAND and looks at him.
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Cork = {}

Cork.NOTCHES = 5
Cork.LIGHTS = 3 -- so much must pull together: a house, or three horses
Cork.WORK = 0.7 -- seconds of pulling in one breath that make a notch
Cork.GRACE = 0.5 -- seconds of breathing in that forgive a late finger
Cork.IDLE = 9 -- seconds without a hand on the rope: she goes free
Cork.THROUGH = 3 -- whole breaths held through without letting go: she sleeps, or does not know what to do
Cork.MOST = 5 -- at the rope at once
Cork.HILL, Cork.MOUTH, Cork.STAND = -26, -5, 36
Cork.BACK = 16 -- studs from his nose, behind the hill, at which a kitten tickles him: that breath counts twice

function Cork.make(seed: number): any
	local rng = Rng.new(seed)
	local breaths, total = {}, 0
	for n = 1, 9 do
		local out, into = 1.5 + 0.7 * rng:Next(), 1.1 + 0.7 * rng:Next()
		if n > 2 and rng:Chance(0.3) then
			out = 1.15 -- a short one: he is ticklish
		end
		breaths[n] = { out = out, into = into }
		total += out + into
	end
	return { breaths = breaths, total = total }
end

function Cork.at(plan: any, seconds: number): (number, boolean, number)
	local round = math.max(0, seconds) // plan.total
	local left = math.max(0, seconds) - round * plan.total
	for n, breath in plan.breaths do
		local number = round * #plan.breaths + n
		if left < breath.out then
			return number, true, left / breath.out
		end
		left -= breath.out
		if left < breath.into then
			return number, false, left / breath.into
		end
		left -= breath.into
	end
	return round * #plan.breaths + #plan.breaths, false, 1
end

function Cork.fat(plan: any, seconds: number): number
	local _, out, share = Cork.at(plan, seconds)
	-- quickly thin, and thick again in a gulp
	local t = math.min(1, share * 2.6)
	local soft = t * t * (3 - 2 * t)
	return if out then 1 - soft else soft
end

function Cork.slot(n: number): (number, number)
	local side = if n % 2 == 0 then 1 else -1
	return side * (n // 2) * 22, Cork.STAND + (n // 2) * 4
end

function Cork.out(notches: number): number
	return math.min(notches, Cork.NOTCHES) * 2
end

return Cork
