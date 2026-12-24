--[[
	Waves: who comes in which night. Pure, and out of the number alone: night 37 is the same for everybody, so two friends can talk about it.

	  Waves.of(night, guests?) -> {
	      night, traits = { id }, rule = Rules.traits(...), ways = how many, machine = { id, asks = { { size, ... }, ... } },
	      waves = { { w, form, list = { { at = seconds, way, kind, size, trick = id | nil } } } } }          five of them, three in the first night
	A guest adds heads and ways; the traits, the machine and the kinds stay the same.
	A new kind comes in the night it is `from`, in every wave; a new machine ends the night it is `from`.
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)
local Rules = require(script.Parent.Rules)

local Waves = {}

local FORMS = { "row", "pair", "feint", "crowd", "ladder", "late" }
local POINTS = { 0.55, 1, 1.4, 3 } -- what a head costs, by size + 1

-- The first night is told, not drawn (NIGHT.md 3): one on the bouncing mushroom, two on the other way, then one who will grow.
local FIRST = {
	{ form = "row", list = { { at = 0, way = 1, kind = "nib", size = 0 } } },
	{
		form = "row",
		list = { { at = 0, way = 2, kind = "nib", size = 0 }, { at = 1.2, way = 2, kind = "nib", size = 0 } },
	},
	{ form = "row", list = { { at = 0, way = 1, kind = "nib", size = 1 } } },
}

local function traits(night: number): { string }
	local count = if night < 5 then 0 elseif night < 15 then 1 else 2 -- two at most: three nobody can hold in his head
	local rng = Rng.new(Rng.seed("traits", night))
	local list, left = {}, table.clone(Rules.TRAITS)
	while #list < count do
		local row = table.remove(left, rng:Int(1, #left))
		table.insert(list, row.id)
		for index = #left, 1, -1 do
			if left[index].id == row.not_with then
				table.remove(left, index)
			end
		end
	end
	return list
end

local function machine(night: number): any
	local rng = Rng.new(Rng.seed("machine", night))
	local best
	if night >= 27 and night % 10 == 7 then
		best = Rules.MachineById.bath
	else
		local known = {}
		for _, row in Rules.MACHINES do
			if row.from == night then
				best = row
			elseif row.from < night and row.id ~= "bath" then
				table.insert(known, row)
			end
		end
		best = best or known[rng:Int(1, #known)]
	end
	local asks = {}
	for index, ask in best.asks do
		asks[index] = table.clone(ask)
	end
	if night > 30 then
		table.insert(asks, { rng:Int(0, 2) })
	end
	return { id = best.id, asks = asks }
end

-- How many ways the ground has: one more for every second guest, six at most.
local function ways(night: number, more: number, guests: number): number
	local count = if night <= 2 then 2 elseif night <= 12 then 3 elseif night <= 50 then 4 else 5
	return math.min(6, count + more + guests // 2)
end

local function wave(w: number, step: number, night: number, count: number, guests: number, rule: any): any
	local rng = Rng.new(Rng.seed("wave", w))
	-- With the machine come fewer, and slowly: as many as in a wave of half the number (night.py).
	local last = step == 5
	local points = 2.6 + 1.5 * math.log(1 + (if last then w // 2 else w) / 5, 2)
	points *= (if last then 0.9 else 0.6 + 0.1 * step) * (1 + 0.5 * guests) * rule.many
	local arrive = Rules.ARRIVE * (if last then 1.4 else 1)
	local known, new = {}, nil
	for _, row in Rules.KINDS do
		if row.from <= night then
			table.insert(known, row)
			new = if row.from == night then row else new
		end
	end
	local cast = {}
	for _ = 1, math.min(#known, 2 + (if night >= 8 then 1 else 0) + (if night >= 25 then 1 else 0)) do
		table.insert(cast, table.remove(known, rng:Int(1, #known)))
	end
	if new and not table.find(cast, new) then
		cast[1] = new
	end
	local form = FORMS[rng:Int(1, #FORMS)]
	local base, list, at = rng:Int(0, count - 1), {}, 0
	while points > 0 and #list < Rules.MOST_AT_ONCE do
		local row = cast[rng:Int(1, #cast)]
		-- Whoever is new is seen first.
		if #list == 0 and new then
			row = new
		end
		local size = row.size
		if rng:Next() < math.min(0.6, w / 300) and night >= 10 then
			size = ({ 0, 1, 1, 2 })[rng:Int(1, 4)]
		end
		if row.id == "same" then
			size = rng:Int(0, 2)
		end
		size = rule.size or size
		local n = #list
		local way
		if form == "row" then
			way = base
		elseif form == "pair" then
			way = base + n % 2
		elseif form == "feint" then
			way = if at < 8 then base else base + count // 2
		elseif form == "crowd" then
			way = rng:Int(0, count - 1)
		elseif form == "ladder" then
			way = base + n // 3
		else
			way = base + (if n % 4 == 3 then 1 else 0)
		end
		table.insert(list, { at = at, way = way % count + 1, kind = row.id, size = size })
		points -= if rule.size then math.max(0.8, POINTS[size + 1]) else POINTS[size + 1]
		at += rng:Float(0.3, 1) * arrive / (4 + math.max(points, 0))
	end
	-- One trick a wave; whichever is new is in every wave of its first night.
	local tricks, fresh = {}, nil
	for _, row in Rules.TRICKS do
		if row.from <= night and not (row.size and rule.size) then
			table.insert(tricks, row)
			fresh = if row.from == night then row else fresh
		end
	end
	if #tricks > 0 and #list > 1 then
		local trick = fresh or tricks[rng:Int(1, #tricks)]
		local one = list[rng:Int(1, #list - 1)]
		one.trick = trick.id
		if trick.size then
			one.size = trick.size
		end
		if trick.id == "rope" then -- the two of them: same way, one step apart
			local other = list[(table.find(list, one) :: number) + 1]
			other.trick, other.way, other.at = "rope", one.way, one.at + 0.7
			table.sort(list, function(a, b)
				return a.at < b.at
			end)
		end
	end
	return { w = w, form = form, list = list }
end

function Waves.of(night: number, guests: number?): any
	local friends = math.clamp(guests or 0, 0, Rules.RIDERS - 1)
	local list = traits(night)
	local rule = Rules.traits(list)
	local count = ways(night, rule.ways, friends)
	local made: any =
		{ night = night, traits = list, rule = rule, ways = count, machine = machine(night), waves = {} }
	for step = 1, if night == 1 then #FIRST else 5 do
		local w = 5 * (night - 1) + step
		if night == 1 then
			made.waves[step] = { w = w, form = FIRST[step].form, list = table.clone(FIRST[step].list) }
		else
			made.waves[step] = wave(w, step, night, count, friends, rule)
		end
	end
	return made
end

return Waves
