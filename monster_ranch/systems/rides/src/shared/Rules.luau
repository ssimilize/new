--!strict
--[[
	Rides, the rules.
		Rules.can(kg) -> may somebody sit on her head
		Rules.speed(studs) -> studs a second
		Rules.runners(pets) -> { { line, kg } }          the lightest of a ranch, five at most; nil: too few
		Rules.race(seed, count) -> { lane }              what happens to whom: the same on every phone
		Rules.at(lane, t, cheers) -> share, act?         where she is t seconds after the start, and what she does there
		Rules.time(lane, cheers) -> seconds              when she is home
		Rules.prizes(lanes, cheers) -> { prize }         one each, none of them bad
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

local Rules = {}

export type Stop = { kind: string, at: number, seconds: number }
export type Lane = { pace: number, stops: { Stop } }

function Rules.can(kg: number): boolean
	return kg >= Config.MIN_KG
end

function Rules.speed(studs: number): number
	return math.clamp(5.4 * math.sqrt(studs), 14, 32)
end

function Rules.runners(pets: { { line: string, kg: number } }): { { line: string, kg: number } }?
	local list = {}
	for _, pet in pets do
		if pet.kg < Config.RUNNER_KG then
			table.insert(list, { line = pet.line, kg = math.floor(pet.kg) })
		end
	end
	if #list < 2 then
		return nil
	end
	table.sort(list, function(a, b)
		return if a.kg == b.kg then a.line < b.line else a.kg < b.kg
	end)
	return table.move(list, 1, math.min(#list, Config.RUNNERS), 1, {})
end

function Rules.race(seed: number, count: number): { Lane }
	local rng = Rng.new(seed)
	local kinds = table.clone(Config.KINDS)
	for index = #kinds, 2, -1 do
		local other = 1 + math.floor(rng:Next() * index)
		kinds[index], kinds[other] = kinds[other], kinds[index]
	end
	local lanes = {}
	for lane = 1, count do
		local stops = {}
		for index = 1, 2 do
			-- Everybody's first stop is another one: five different stories side by side.
			local kind = if index == 1
				then kinds[(lane - 1) % #kinds + 1]
				else Config.KINDS[1 + math.floor(rng:Next() * #Config.KINDS)]
			local row = Config.STOPS[kind]
			stops[index] = {
				kind = kind,
				at = (if index == 1 then 0.16 else 0.56) + 0.26 * rng:Next(),
				seconds = row.from + (row.to - row.from) * rng:Next(),
			}
		end
		lanes[lane] = { pace = 1 / (Config.RUN * (0.92 + 0.16 * rng:Next())), stops = stops }
	end
	return lanes
end

-- How long she dawdles there: cheers wake her up, first at the first stop, then at the second.
local function dawdles(lane: Lane, cheers: number): { number }
	local saved, out = cheers * Config.CHEER_WORTH, {}
	for index, stop in lane.stops do
		local cut = math.min(saved, stop.seconds - 0.3)
		saved -= cut
		out[index] = stop.seconds - cut
	end
	return out
end

function Rules.at(lane: Lane, t: number, cheers: number): (number, string?)
	if t <= 0 then
		return 0, nil
	end
	local share, left = 0, t
	local long = dawdles(lane, cheers)
	for index, stop in lane.stops do
		local need = (stop.at - share) / lane.pace
		if need > left then
			return share + left * lane.pace, nil
		end
		share, left = math.max(share, stop.at), left - math.max(0, need)
		local move = Config.STOPS[stop.kind].move
		if left < long[index] then
			return share + move * left, stop.kind
		end
		share += move * long[index]
		left -= long[index]
	end
	return math.min(1, share + left * lane.pace), nil
end

function Rules.time(lane: Lane, cheers: number): number
	local share, t = 0, 0
	local long = dawdles(lane, cheers)
	for index, stop in lane.stops do
		t += math.max(0, stop.at - share) / lane.pace + long[index]
		share = math.max(share, stop.at) + Config.STOPS[stop.kind].move * long[index]
	end
	return t + (1 - share) / lane.pace
end

function Rules.prizes(lanes: { Lane }, cheers: { number }): { string }
	local out, taken = {}, {}
	local function give(lane: number, prize: string)
		out[lane], taken[prize] = prize, true
	end
	local first, last, loved = 1, 1, nil :: number?
	for index, lane in lanes do
		local t = Rules.time(lane, cheers[index] or 0)
		if t < Rules.time(lanes[first], cheers[first] or 0) then
			first = index
		end
		if t > Rules.time(lanes[last], cheers[last] or 0) then
			last = index
		end
	end
	give(first, "first")
	for index in lanes do
		local count = cheers[index] or 0
		if not out[index] and count > 0 and (not loved or count > (cheers[loved] or 0)) then
			loved = index
		end
	end
	if loved then
		give(loved, "cheer")
	end
	if not out[last] then
		give(last, "brave")
	end
	for index, lane in lanes do
		if not out[index] then
			local prize = lane.stops[1].kind
			give(index, if taken[prize] then lane.stops[2].kind else prize)
		end
	end
	return out
end

return Rules
