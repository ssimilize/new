--!strict
--[[
	Wash: seven rounds in the washing machine. In every round the drum jerks once: hold on just then, and the last round throws you further.

	  Wash.new(now) -> wash                    the door stands open
	  Wash.enter(wash, who, size, now) -> boolean, why?       "shut" "full" "twice"
	  Wash.hold(wash, who, now) -> boolean     true = that was the jerk (once a round)
	  Wash.phase(wash, now) -> "open" | "turns" | "over", round 1..7, share of the round
	  Wash.spin(round, share) -> radians       how far the drum has turned in this round: left, right, and the last one very fast
	  Wash.out(wash, who) -> up, away          how they fly out at the back
]]

local WASH = require(script.Parent.Config).WASH

export type Wash = { shuts: number, who: { [any]: any }, count: number, hill: boolean }

local Wash = {}

function Wash.new(now: number): Wash
	return { shuts = now + WASH.door, who = {}, count = 0, hill = false }
end

function Wash.phase(wash: Wash, now: number): (string, number, number)
	if now < wash.shuts then
		return "open", 0, 0
	end
	local round = (now - wash.shuts) / WASH.round
	if round >= #WASH.rounds then
		return "over", #WASH.rounds, 1
	end
	return "turns", math.floor(round) + 1, round % 1
end

function Wash.enter(wash: Wash, who: any, size: number, now: number): (boolean, string?)
	if wash.who[who] then
		return false, "twice"
	elseif Wash.phase(wash, now) ~= "open" then
		return false, "shut"
	elseif wash.count >= WASH.most or (size == 3 and wash.hill) then
		return false, "full"
	end
	wash.who[who] = { size = size, held = 0, last = 0 }
	wash.count += 1
	wash.hill = wash.hill or size == 3
	return true, nil
end

function Wash.hold(wash: Wash, who: any, now: number): boolean
	local one = wash.who[who]
	local phase, round, share = Wash.phase(wash, now)
	if not one or phase == "open" then
		return false
	elseif round > 1 and (share < WASH.late or phase == "over") then
		-- Just after the jerk: it belongs to that round, if nothing has been tried in it.
		local before = if phase == "over" then round else round - 1
		if one.last >= before then
			return false
		end
		one.last = before
		one.held += 1
		return true
	elseif one.last == round then
		return false
	end
	one.last = round -- one try a round: holding all the time is not holding on
	local good = share >= WASH.early
	if good then
		one.held += 1
	end
	return good
end

function Wash.spin(round: number, share: number): number
	local what = WASH.rounds[round]
	local turns = if what == "spin" then 3 * share * share elseif what == "right" then -share else share
	-- The jerk: it stops for a blink and catches up.
	local jerk = math.max(0, 1 - math.abs(share - WASH.jerk) / 0.08)
	return (turns - 0.06 * jerk) * 2 * math.pi
end

function Wash.out(wash: Wash, who: any): (number, number)
	local one = wash.who[who]
	local speed = WASH.throw + WASH.each * (if one then one.held else 0)
	return speed * 0.8, speed * 0.7
end

return Wash
