--!strict
--[[
	Work, the rules: how quick each place is and what lies in the store after some hours. The server counts with them when somebody
	comes back; the phone counts with them to show the heaps grow.

		Rules.rates(crew, spots, most) -> { [place] = units an hour }
		      crew = { [place] = { size, own } } who works, spots = { [place] = { x, z } }, most = places that may work at once
		Rules.run(store, rates, hours, room) -> made      changes `store`; room = hours a store holds. made = { [good] = units }
		Rules.room(rates, good, hours) -> units            how much of it fits
		Rules.share(store, rates, good, hours) -> 0..1     how full it looks
]]

local Config = require(script.Parent.Config)

export type Crew = { [string]: { size: number, own: boolean? } }
export type Spots = { [string]: { x: number, z: number } }
export type Goods = { [string]: number }

local Rules = {}

local SLICE = 0.1 -- hours

-- The places beside one, the nearest first.
local function beside(id: string, spots: Spots, crew: Crew, only: string?): { string }
	local list, me = {}, spots[id]
	for other, spot in spots do
		local far = math.sqrt((spot.x - me.x) ^ 2 + (spot.z - me.z) ^ 2)
		if
			other ~= id
			and crew[other]
			and Config.ById[other].makes
			and (not only or only == other)
			and far <= Config.BESIDE
		then
			table.insert(list, { id = other, far = far })
		end
	end
	table.sort(list, function(a, b)
		return if a.far ~= b.far then a.far < b.far else a.id < b.id
	end)
	local ids = {}
	for index, one in list do
		ids[index] = one.id
	end
	return ids
end

function Rules.beside(id: string, spots: Spots, crew: Crew): { string }
	local helps = Config.ById[id].helps
	if not helps or not spots[id] then
		return {}
	end
	local list = beside(id, spots, crew, helps.only)
	return table.move(list, 1, math.min(#list, helps.near), 1, {})
end

function Rules.rates(crew: Crew, spots: Spots, most: number): Goods
	local works: Crew, count = {}, 0
	for _, row in Config.List do
		if crew[row.id] and spots[row.id] and count < most then
			works[row.id] = crew[row.id]
			count += 1
		end
	end
	local rates: Goods = {}
	for id, who in works do
		if Config.ById[id].makes then
			rates[id] = Config.PACE[who.size + 1] * (if who.own then Config.OWN else 1)
		end
	end
	for id in works do
		local helps = Config.ById[id].helps
		if helps then
			for _, other in Rules.beside(id, spots, works) do
				rates[other] *= helps.times
			end
		end
	end
	return rates
end

function Rules.room(rates: Goods, good: string, hours: number): number
	local sum = 0
	for id, rate in rates do
		if Config.ById[id].makes == good then
			sum += rate * hours
		end
	end
	return sum
end

function Rules.run(store: Goods, rates: Goods, hours: number, room: number): Goods
	local made: Goods = {}
	local left = math.clamp(hours, 0, Config.LAST)
	while left > 1e-6 do
		local slice = math.min(SLICE, left)
		left -= slice
		local moved = false
		for _, row in Config.List do
			local good, rate = row.makes, rates[row.id]
			if good and rate then
				local n = math.min(rate * slice, Rules.room(rates, good, room) - (store[good] or 0))
				if n > 1e-9 and row.takes then
					local both, any = math.huge, 0
					for _, what in row.takes do
						both = math.min(both, store[what] or 0)
						any = math.max(any, store[what] or 0)
					end
					if #row.takes > 1 and both > 1e-9 then -- everything is there: twice as much comes out
						n = math.min(n, both)
						for _, what in row.takes do
							store[what] -= n
						end
						n *= 2
					else
						n = math.min(n, any)
						for _, what in row.takes do
							if (store[what] or 0) >= n and n > 0 then
								store[what] -= n
								break
							end
						end
					end
				end
				if n > 1e-9 then
					store[good] = (store[good] or 0) + n
					made[good] = (made[good] or 0) + n
					moved = true
				end
			end
		end
		if not moved then
			break -- everything is full, or waits
		end
	end
	return made
end

function Rules.share(store: Goods, rates: Goods, good: string, room: number): number
	-- Where nobody works any more, what lies there is measured by what a kitten would have made.
	local most = math.max(Rules.room(rates, good, room), Config.PACE[1] * room)
	return math.clamp((store[good] or 0) / most, 0, 1)
end

return Rules
