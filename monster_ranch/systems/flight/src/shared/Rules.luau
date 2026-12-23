--!strict
--[[
	Rules: from the numbers of a launch to the plan of a flight, and from what was caught to metres and stars.
	The server's plan is the one that counts. The phone makes its own with the same lines and never waits.

		local plan = Rules.plan({ id = 4, seed = 99, base = 312.4, crew = crew, chain = 5 })
		Rules.metres(plan, 21)          what the flight reached
		Rules.stars(plan, plain, true)  what it pays
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Laws = require(ReplicatedStorage.Content.Laws)
local SkyRules = require(ReplicatedStorage.Content.SkyRules)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

export type Crew = { line: string, trick: string, strength: number }
export type Plan = {
	id: number,
	seed: number,
	by: string,
	base: number, -- metres before rings, five digits
	top: number, -- the same as z, four decimals
	climb: number, -- seconds
	turn: number, -- seconds at the top, while the rings fire
	dive: number?, -- seconds, when they are fixed
	chain: number,
	crew: { Crew },
	multiplier: number,
	opens: boolean,
	rule: string?, -- a sky rule for the whole climb, whatever the place
	script: string?,
	trail: string?, -- what the flyer wears (content/Trails.luau)
	egg: boolean?, -- false: nobody picks an egg up there, straight down again
	nest: boolean?, -- false: there is no choice of nests, she takes the best one with her
}

local Rules = {}

-- Five digits: what both sides build on, whatever the last bit of their logarithms says.
function Rules.round(metres: number): number
	return tonumber(string.format("%.4e", math.max(metres, 1))) :: number
end

-- The sky rule that holds in a place on this flight.
function Rules.ruleAt(plan: { rule: string? }, place: number): string?
	if plan.rule then
		return plan.rule
	end
	local rule = SkyRules.ofZone(Laws.zone(place))
	return if rule then rule.id else nil
end

-- No Ceiling holds where the flight ends: a long course, and rings without a limit until the third miss.
function Rules.endless(plan: { rule: string?, top: number }): boolean
	return Rules.ruleAt(plan, math.floor(plan.top + 1e-6) + 1) == "endless"
end

function Rules.plan(source: { [string]: any }): Plan
	local base = Rules.round(source.base)
	local seconds = source.seconds or {}
	local plan: Plan = {
		id = source.id,
		seed = source.seed,
		by = source.by or "jump",
		base = base,
		top = math.floor(Laws.z(base) * 10000 + 0.5) / 10000,
		climb = 0,
		turn = seconds.top or Config.ROCKET,
		dive = seconds.dive,
		chain = source.chain or 0,
		crew = source.crew or {},
		multiplier = source.multiplier or 1,
		opens = source.opens ~= false,
		rule = source.rule,
		script = source.script,
		trail = source.trail,
		egg = if source.egg == false then false else nil,
		nest = if source.nest == false then false else nil,
	}
	plan.climb = seconds.climb
		or if Rules.endless(plan) then Config.ENDLESS_SECONDS else Laws.climbSeconds(plan.top)
	return plan
end

-- The cloud beast of Fluff Peaks sneezes behind this flight (world_fluff, Moments, act 2 draws the same number).
function Rules.sneezed(plan: { top: number, seed: number }): boolean
	return plan.top > Config.SNEEZE.z and Rng.new(Rng.seed(plan.seed, "fluff", 2)):Int(1, 2) == 1
end

-- Metres reached with so many rings that push.
function Rules.metres(plan: Plan, rings: number): number
	local blown = if Rules.sneezed(plan) then Config.SNEEZE.metres else 0
	return plan.base * Laws.ringPush(rings, Rules.endless(plan)) + blown
end

-- Metres of a flight that broke off after `t` seconds of its climb.
function Rules.brokenOff(plan: Plan, t: number): number
	return Laws.metres(Laws.climbAt(t / plan.climb, plan.top, plan.climb))
end

function Rules.stars(plan: Plan, plain: number, bullseye: boolean): number
	return math.floor(plain * plan.multiplier * (if bullseye then Config.BULLSEYE_STARS else 1) + 1e-6)
end

return Rules
