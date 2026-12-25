--!strict
--[[
	Pals: who lives here and takes one along: the pig, the sheep and the chick of the tower, the bear hugs, the mobile is a crane.

	  Pals.sheep(unix) -> "naps" | "looks" | "shakes", 0..1      by the clock, the same for everybody
	  Pals.on(x, y, z, base) -> boolean                          she is on the sheep; base = height of the ground under the tower
	  Pals.pig(x, up, z) -> boolean                              on the belly of the pig; up = over the ground
	  Pals.top(x, up, z) -> boolean                              up on the cushion with the needles
	  Pals.needle(t) -> x, up, z, stitch                         onto the knob, up and down with it, back on the cushion; stitch = how
	                                                             far the needle is from where it stands
	  Pals.sees(t, n) -> i, 0..1                                 which of the n lands of Pals.lands() she looks at, and how far it has
	                                                             turned there
	  Pals.lands() -> { land }                                   what one sees from the knob today
	  Pals.lift(t) -> x, up, z, 0..1                             the way of the crane, t = 0..1; up from the ground
	  Pals.hug(t) -> x, up, z, squeeze                           into his arms, and up onto his head
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
local Config = require(script.Parent.Config)

local Pals = {}
local SHEEP, LIFT, HUG, NEEDLE, PIG = Config.SHEEP, Config.LIFT, Config.HUG, Config.NEEDLE, Config.PIG
local HOP, OFF = 0.15, 0.87 -- of the way of the needle: so long up to its knob, and from then on down again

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

local function tower(x: number, z: number, r: number): boolean
	return (x - NEEDLE.x) ^ 2 + (z - NEEDLE.z) ^ 2 < r * r
end

function Pals.pig(x: number, up: number, z: number): boolean
	return tower(x, z, PIG.r) and up > PIG.low and up < PIG.high
end

function Pals.top(x: number, up: number, z: number): boolean
	return tower(x, z, NEEDLE.r) and up > NEEDLE.low and up < NEEDLE.low + 80
end

function Pals.needle(t: number): (number, number, number, number)
	local knob, to = NEEDLE.knob, NEEDLE.to
	local on = soft(t / HOP) * (1 - soft((t - OFF) / (1 - OFF)))
	local knits = math.clamp((t - HOP) / (OFF - HOP), 0, 1)
	local stitch = math.sin(knits * NEEDLE.stitches * 2 * math.pi) * NEEDLE.stitch
	return to.x + (knob.x - to.x) * on,
		NEEDLE.up + (knob.up - NEEDLE.up) * on + stitch + math.sin(on * math.pi) * 10,
		to.z + (knob.z - to.z) * on,
		stitch
end

function Pals.lands(): { any }
	local list = {}
	for _, id in NEEDLE.sees do
		if Lands.open(id) and #list < 3 then
			table.insert(list, Lands.ById[id])
		end
	end
	return list
end

function Pals.sees(t: number, n: number): (number, number)
	local at = math.clamp((t - HOP * 0.5) / (OFF - HOP * 0.5), 0, 0.9999) * n
	return at // 1 + 1, soft(at % 1 * 3)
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
		HUG.seat * soft(t * 4) + (HUG.up - HUG.seat) * go + math.sin(go * math.pi) * HUG.arc,
		HUG.z + (HUG.to.z - HUG.z) * go,
		squeeze
end

return Pals
