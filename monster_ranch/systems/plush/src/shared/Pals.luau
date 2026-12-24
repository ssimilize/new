--!strict
--[[
	Pals: three who live here and take one along: the sheep in the middle of the tower shakes herself, the bear hugs, the mobile is a crane.

	  Pals.sheep(unix) -> "naps" | "looks" | "shakes", 0..1      by the clock, the same for everybody
	  Pals.on(x, y, z, base) -> boolean                          she is on the sheep; base = height of the ground under the tower
	  Pals.lift(t) -> x, up, z, 0..1                             the way of the crane, t = 0..1; up from the ground
	  Pals.hug(t) -> x, up, z, squeeze                           into his arms, and up onto his head
]]

local Config = require(script.Parent.Config)

local Pals = {}
local SHEEP, LIFT, HUG = Config.SHEEP, Config.LIFT, Config.HUG

function Pals.sheep(unix: number): (string, number)
	local t = unix % SHEEP.every
	if t < SHEEP.looks then
		return "looks", t / SHEEP.looks
	elseif t < SHEEP.looks + SHEEP.shakes then
		return "shakes", (t - SHEEP.looks) / SHEEP.shakes
	end
	return "naps", (t - SHEEP.looks - SHEEP.shakes) / (SHEEP.every - SHEEP.looks - SHEEP.shakes)
end

function Pals.on(x: number, y: number, z: number, base: number): boolean
	return (x - SHEEP.x) ^ 2 + (z - SHEEP.z) ^ 2 < SHEEP.r ^ 2
		and y > base + SHEEP.low
		and y < base + SHEEP.high
end

local function soft(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Pals.lift(t: number): (number, number, number, number)
	-- Once round under each star, each round higher and wider; at the end onto the cloud.
	local turn, wide = t * LIFT.rounds * 2 * math.pi, LIFT.wide * soft(t * 4)
	local x, z = LIFT.x + math.sin(turn) * wide, LIFT.z + math.cos(turn) * wide
	local over = soft((t - 0.85) / 0.15)
	local up = 6 + (LIFT.up + 10 - 6) * soft(t / 0.9)
	return x + (LIFT.to.x - x) * over, up + (LIFT.up - up) * over, z + (LIFT.to.z - z) * over, over
end

function Pals.hug(t: number): (number, number, number, number)
	local go = soft((t - HUG.lifts) / (1 - HUG.lifts))
	local squeeze = soft(t * 4) * (1 - soft((t - HUG.lifts) * 6))
	return HUG.x + (HUG.to.x - HUG.x) * go,
		HUG.seat * soft(t * 4) + (HUG.up - HUG.seat) * go + math.sin(go * math.pi) * 26,
		HUG.z + (HUG.to.z - HUG.z) * go,
		squeeze
end

return Pals
