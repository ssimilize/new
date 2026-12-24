--!strict
--[[
	The rope: a cart full of cushions, and three moles who want it down their hole. She takes the other end. The moles dig in their heels, heave,
	and are out of breath. While they heave only somebody heavy stays where she is; while they pant only somebody with quick legs gets
	the cart along. So: a house against the heave, a horse in between, and that against three who do not wait.

		Rope.make(seed) -> { beats = { { pant, heave } } }     they come round again
		Rope.at(plan, age) -> "pant" | "heels" | "heave", left       what they do now, and for how many seconds more
		Rope.pull(phase, size) -> number a second              how far she gets the cart (1 = home), or loses it (below 0)
		Rope.sum(phase, sizes) -> number                       several on the rope: the first counts whole, the others a third
	now = { seed, since = when somebody took it, p = -1 .. 1 where the cart was, at = when that was, rate = how fast it goes, who }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Rope = {}

Rope.GRIP = 24 -- studs from the cart to her end, to +z
Rope.REACH = 13 -- so near to it she holds it
Rope.WAY = 13 -- studs the cart goes for 1
Rope.HEELS = 0.7 -- seconds one sees it coming
Rope.READY = 1.4 -- seconds after she took it
Rope.TWO = -0.12 -- two of them hold against the heave, even if both are only horses
Rope.BRACE = 0.3 -- so long the first jerk takes: whoever slides up with it is not too late
-- of a kitten, a horse, a house, a hill
local PULL = {
	pant = { 0.04, 0.2, 0.035, 0.08 },
	heels = { -0.02, 0.08, 0.02, 0.05 },
	heave = { -0.6, -0.5, -0.05, 0 },
}

function Rope.make(seed: number): any
	local rng, beats = Rng.new(seed), {}
	for n = 1, 8 do
		-- now and then they gather breath only for a moment
		local short = n > 2 and rng:Next() < 0.3
		beats[n] = {
			pant = if n == 1 then 0.6 elseif short then 0.8 else 1.5 + rng:Next() * 1.1,
			heave = 1 + rng:Next() * 0.9,
		}
	end
	return { beats = beats }
end

function Rope.at(plan: any, age: number): (string, number)
	age -= Rope.READY
	if age < 0 then
		return "pant", -age
	end
	local all = 0
	for _, beat in plan.beats do
		all += beat.pant + Rope.HEELS + beat.heave
	end
	age %= all
	for _, beat in plan.beats do
		if age < beat.pant then
			return "pant", beat.pant - age
		elseif age < beat.pant + Rope.HEELS then
			return "heels", beat.pant + Rope.HEELS - age
		elseif age < beat.pant + Rope.HEELS + beat.heave then
			return "heave", beat.pant + Rope.HEELS + beat.heave - age
		end
		age -= beat.pant + Rope.HEELS + beat.heave
	end
	return "pant", 0
end

function Rope.pull(phase: string, size: number): number
	return PULL[phase][size + 1]
end

function Rope.sum(phase: string, sizes: { number }): number
	if #sizes == 0 then
		return if phase == "heave" then -0.3 else 0
	end
	local best, rest, strong = -math.huge, 0, 0
	for _, size in sizes do
		local pull = Rope.pull(phase, size)
		best = math.max(best, pull)
		rest += math.max(0, pull)
		strong += if size >= 1 then 1 else 0
	end
	if phase == "heave" and strong >= 2 then
		best = math.max(best, Rope.TWO)
	end
	return best + (rest - math.max(0, best)) / 3
end

return Rope
