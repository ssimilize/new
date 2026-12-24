--[[
	The lamps that go out, server. Nobody begins it: whoever touches one has lit it. Rules: shared/Kinds/Lamps.

	open[task].now = see shared; who = { [u<id>] = true } has lit one
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Lamps)

local Lamps = {}

local AROUND = 70

local function dark(round: number): { any }
	return table.create(Plan.count(round), false)
end

function Lamps.Open(_shelf: any, _place: any, seed: number): any
	return { seed = seed, round = 1, lit = dark(1), glad = 0, who = {} }
end

function Lamps.Tick(shelf: any, place: any, now: any, _seconds: number)
	local time = shelf.Now()
	if time - now.glad < Plan.REST then
		return
	end
	local lamps, burns = Plan.make(now.seed).lamps, Plan.burns(now.round)
	local here, news, all = shelf.Mount:Within(place.x, place.z, Plan.WIDE + 14), false, true
	for n, when in now.lit do
		if when and time - when > burns then
			now.lit[n], when, news = false, false, true
		end
		local lamp = lamps[n]
		for _, player in here do
			local at = shelf.Mount:Where(player)
			local far = math.sqrt((at.x - place.x - lamp.x) ^ 2 + (at.z - place.z - lamp.z) ^ 2)
			if Plan.touch(lamp, shelf.Size(player), far) then
				-- whoever stays beside it only keeps it alight: that is said once a second, not five times
				news = news or not when or time - when > 1
				now.lit[n] = if when and time - when <= 1 then when else time
				now.who["u" .. player.UserId] = true
				break
			end
		end
		all = all and now.lit[n] ~= false
	end
	if all then
		news = true
		if now.round >= Plan.ROUNDS then
			local helped = {}
			for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
				if now.who["u" .. player.UserId] then
					table.insert(helped, player)
				end
			end
			shelf.Solve(place.id, helped)
		else
			now.round += 1
			now.lit, now.glad = dark(now.round), time
		end
	end
	if news then
		shelf.Show(place.id)
	end
end

function Lamps.Idle(shelf: any, place: any, now: any)
	if next(now.who) then
		shelf.Again(place.id)
	end
end

function Lamps.Hint(shelf: any, place: any, now: any, player: any): any
	local lamps, at = Plan.make(now.seed).lamps, shelf.Mount:Where(player)
	local x, z = if at then at.x - place.x else 0, if at then at.z - place.z else 0
	local best, least = nil, math.huge
	for n, when in now.lit do
		local far = (lamps[n].x - x) ^ 2 + (lamps[n].z - z) ^ 2
		if not when and far < least then
			best, least = lamps[n], far
		end
	end
	best = best or lamps[1]
	return { x = place.x + best.x, z = place.z + best.z, size = if best.high then 1 else 0 }
end

return Lamps
