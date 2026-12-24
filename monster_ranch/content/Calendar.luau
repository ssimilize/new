--!strict
--[[
	Calendar: what is the same on every server because it follows from the time alone (design/wild/CALENDAR.md, NUMBERS.md 13).
	A day begins at 05:00 UTC, a week on Saturday at 05:00 UTC.

	  Calendar.day(unix) -> n            Calendar.week(unix) -> n
	  Calendar.guests(day, land) -> { line }             families of other lands that are in this open land on this day, made of its stuff.
	                                     Eighteen at a time, none in two places; six of them move every morning, each stays three days
	                                     (NUMBERS.md 21.4). With all nine lands open: two in each, and after 48 days each
	                                     has been in every land. As long as some are folded (Lands.open) all eighteen are in the open
	                                     ones: the nine of CREEP (three of each of these lands, never a legend) that creep out early,
	                                     and families of the open lands that visit each other. What lives in the other folded lands
	                                     stays a secret. After its three days each goes on to another land
	  Calendar.due(line, own) -> days | nil              one of the nine, and its land is still folded: so many of her own days (own: 0 on
	                                     her first) until it comes out from under its blanket; nil = it is not (or no longer) under one
	  Calendar.creeps(line) -> 1..9 | nil                one of the nine: the how manieth
	  Calendar.came(day) -> { { line, land } }           who is new this morning
	  Calendar.visits(day, line) -> land id | nil, first day       where this family is a guest today, and since when
	  Calendar.champions(week) -> { { land, n } }        three walk the roads of the open lands: a first, a second and a third one, each in another
	                                     land. With three lands open all nine in three weeks, with nine all 27 in nine
]]

local Lands = require(script.Parent.Lands)
local Lines = require(script.Parent.Lines)

local DAY, FIVE, SATURDAY = 86400, 18000, 172800 -- seconds; the first of January 1970 was a Thursday
local LANDS = #Lands.List
local STAY = 3 -- days a guest is in one land

local index: { [string]: number } = {}
for i, row in Lands.List do
	index[row.id] = i - 1
end

local Calendar = {}

function Calendar.day(unix: number): number
	return (unix - FIVE) // DAY
end

function Calendar.week(unix: number): number
	return (unix - FIVE - SATURDAY) // (7 * DAY)
end

-- The eighteen places turn on different days: a place is one of the two of a land, the first for its easy families, the second for the
-- rare ones. In its n-th visit it shows a family of the land `step` further on, by turns the one and the other of the pair. As two
-- places are at most one visit apart, one family can never be in both. After sixteen visits a place has shown all sixteen.
local function visit(day: number, here: number, half: number): (number, number)
	local late = (2 * here + half) % STAY
	local n = (day + late) // STAY
	return n, STAY * n - late
end

local function guest(day: number, here: number, half: number): string
	local n = visit(day, here, half) + 3 * half
	local step = (n + n // 8 % 2) % 8 -- comes round after sixteen visits, so any sixteen in a row are all different
	return Lands.List[(here + 1 + step) % LANDS + 1].homes[2 * half + n % 2 + 1]
end

-- While lands are folded: one long row of arrivals, MORNING of them each day. Who is here are the last ALL of the row, and as the row
-- repeats itself only after ALL families or more, none of them is here twice. A legend never creeps out from under the cloud.
local ALL = 2 * LANDS
local MORNING = ALL // STAY

local function visitor(families: { string }, line: string)
	if Lines.ById[line].rarity < 4 then
		table.insert(families, line)
	end
end

-- Which folded lands somebody creeps out of, and in which order she meets them: one every second day of her own.
local CREEP = { "foil", "film", "moon" }
local turn: { [string]: number } = {}
local creeping: { string } = {}
for floor = 1, 4 do
	for _, id in CREEP do
		visitor(creeping, Lands.List[index[id] + 1].homes[floor])
	end
end
for k, line in creeping do
	turn[line] = k
end

function Calendar.creeps(line: string): number?
	return turn[line]
end

function Calendar.due(line: string, own: number): number?
	local k = turn[line]
	if not k or Lands.open(Lines.ById[line].world) then
		return nil
	end
	local days = 2 * (k - 1) - own
	return if days > 0 then days else nil
end

-- { line, land, first }
local function hidden(day: number): { any }
	local open, folded, at = {}, {}, {}
	for _, row in Lands.List do
		table.insert(if Lands.open(row.id) then open else folded, row)
	end
	for i, row in open do
		at[row.id] = i - 1
	end
	-- Floor by floor three that creep out, then one of each open land: so every morning brings both kinds, to all lands alike.
	local families = {}
	for floor = 1, 4 do
		for i = 3 * floor - 2, 3 * floor do
			if creeping[i] and not at[Lines.ById[creeping[i]].world] then
				table.insert(families, creeping[i])
			end
		end
		for _, row in open do -- those of the open lands visit each other
			visitor(families, row.homes[floor])
		end
	end
	for _, row in folded do -- never in our order of opening: too few are left, so the others come as well
		for _, line in if #families < ALL then row.homes else {} do
			if not turn[line] then
				visitor(families, line)
			end
		end
	end
	local list = {}
	for from = day - STAY + 1, day do
		local go = from // STAY -- one more each time the same one sets out: on to the next land, and round again
		for n = MORNING * from, MORNING * from + MORNING - 1 do
			local i = n % #families
			local line = families[i + 1]
			local own = at[Lines.ById[line].world]
			local land = if own
				then open[(own + 1 + go % (#open - 1)) % #open + 1]
				else open[((turn[line] or i) + go) % #open + 1]
			table.insert(list, { line = line, land = land.id, first = from })
		end
	end
	return list
end

local function all(day: number): { any }
	local list = {}
	for i, row in Lands.List do
		if not Lands.open(row.id) then
			return hidden(day)
		end
		for half = 0, 1 do
			local _, first = visit(day, i - 1, half)
			table.insert(list, { line = guest(day, i - 1, half), land = row.id, first = first })
		end
	end
	return list
end

function Calendar.guests(day: number, land: string): { string }
	local list = {}
	for _, one in all(day) do
		if one.land == land then
			table.insert(list, one.line)
		end
	end
	return list
end

function Calendar.came(day: number): { { line: string, land: string } }
	local new = {}
	for _, one in all(day) do
		if one.first == day then
			table.insert(new, { line = one.line, land = one.land })
		end
	end
	return new
end

function Calendar.visits(day: number, line: string): (string?, number?)
	for _, one in all(day) do
		if one.line == line then
			return one.land, one.first
		end
	end
	return nil, nil
end

function Calendar.champions(week: number): { { land: string, n: number } }
	local open, out = {}, {}
	for _, row in Lands.List do
		if Lands.open(row.id) then -- nobody walks where nobody can go
			table.insert(open, row.id)
		end
	end
	for n = 1, if #open > 0 then 3 else 0 do
		table.insert(out, { land = open[(week + math.max(1, #open // 3) * (n - 1)) % #open + 1], n = n })
	end
	return out
end

return Calendar
