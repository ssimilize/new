--[[
	The snorer, server. Nobody begins it: whoever is small in the bubble and grows has burst it. Rules: shared/Kinds/Bubble.

	open[task].now = see shared; who = { [u<id>] = true } has burst one with a bang
	Oops "pff": too soon        Oops "sneeze": too late, she flies
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Bubble)

local Bubble = {}

local AROUND = 90
local GENTLE = 0.7 -- the same for who has asked for more time
local LATE = 0.3 -- seconds her finger is ahead of what is known here
local inside: { [string]: { [any]: boolean } } = {} -- [task][player]: she stood small in it a moment ago

local function nose(place: any): (number, number)
	local turn = place.turn or 0
	return place.x + math.sin(turn) * Plan.NOSE, place.z + math.cos(turn) * Plan.NOSE
end

function Bubble.Open(shelf: any, place: any, seed: number): any
	inside[place.id] = {}
	return { seed = seed, n = 1, since = shelf.Now(), loud = 0, ends = false, who = {} }
end

function Bubble.Tick(shelf: any, place: any, now: any, _seconds: number)
	local time, id = shelf.Now(), place.id
	local before = inside[id]
	local x, z = nose(place)
	if time < now.since then
		inside[id] = {}
		return
	end
	local plan = Plan.make(now.seed)
	local age = time - now.since
	local wide, phase = Plan.at(plan, now.n, now.loud, age)
	local from, to = Plan.full(plan, now.n, now.loud)
	local here, grown, best = {}, {}, 0
	local all = shelf.Mount:Within(x, z, Plan.REACH)
	local late = if shelf.Gentle(all) then GENTLE else LATE
	for _, player in all do
		local size = shelf.Size(player)
		if size == 0 then
			here[player] = true
		elseif before[player] and wide > 0.12 then
			table.insert(grown, player)
			best = math.max(best, size)
		end
	end
	inside[id] = here
	local what
	if #grown > 0 then
		what = if age >= from and age <= to + late then "bang" else "pff"
	elseif phase == "over" and age > to + late then
		what = if next(here) then "sneeze" else "gone"
	end
	if not what then
		return
	end
	local loud = 0
	if what == "bang" then
		loud = Plan.bang(Plan.breath(plan, now.n), best)
		now.loud += loud
		for _, player in grown do
			now.who["u" .. player.UserId] = true
		end
	elseif what == "pff" then
		for _, player in grown do
			shelf.Oops(player, id, "pff")
		end
	elseif what == "sneeze" then
		for player in here do
			shelf.Mount:Lend(player, { studs = 70 }, 2)
			shelf.Oops(player, id, "sneeze")
		end
	end
	now.ends = { at = time, what = what, loud = loud, top = Plan.breath(plan, now.n).top }
	now.n += 1
	now.since = time + (if what == "gone" then 0 else Plan.AFTER)
	inside[id] = {}
	shelf.Show(id)
	if now.loud >= Plan.WAKES then
		local all = {}
		for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
			if now.who["u" .. player.UserId] then
				table.insert(all, player)
			end
		end
		shelf.Solve(id, all)
	end
end

function Bubble.Idle(shelf: any, place: any, now: any)
	inside[place.id] = {}
	if next(now.who) then
		shelf.Again(place.id)
	elseif shelf.Now() - now.since > 20 then -- it has slept on without anybody: from its first breath again when somebody comes
		now.n, now.since = 1, shelf.Now()
	end
end

function Bubble.Close(_shelf: any, place: any, _now: any)
	inside[place.id] = nil
end

function Bubble.Hint(shelf: any, place: any, now: any, player: any): any
	local x, z = nose(place)
	if not shelf.Mount:Where(player) then
		return { x = x, z = z, size = 1 }
	end
	local plan, age = Plan.make(now.seed), shelf.Now() - now.since
	local from, to = Plan.full(plan, now.n, now.loud)
	return { x = x, z = z, size = if age >= from + 0.1 and age <= to then 1 else 0 }
end

return Bubble
