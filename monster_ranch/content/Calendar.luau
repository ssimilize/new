--!strict
--[[
	Calendar: what is the same on every server because it follows from the time alone (design/wild/CALENDAR.md, NUMBERS.md 13).
	A day begins at 05:00 UTC, a week on Saturday at 05:00 UTC.

	  Calendar.day(unix) -> n            Calendar.week(unix) -> n
	  Calendar.guests(week, land) -> { line, line }      two families of other lands are here this week, made of the stuff of this
	                                     land: 18 a week, none in two places; after sixteen weeks each has been in every land
	  Calendar.visits(week, line) -> land id | nil       where this family is a guest this week
	  Calendar.champions(week) -> { { land, n } }        three of the 27 walk the roads: a first, a second and a third one; all in nine weeks
]]

local Lands = require(script.Parent.Lands)

local DAY, FIVE, SATURDAY = 86400, 18000, 172800 -- seconds; the first of January 1970 was a Thursday
local LANDS = #Lands.List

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

-- One of the two easy families of a land and one of the two rare ones of another land, both change every week.
function Calendar.guests(week: number, land: string): { string }
	local here, half = index[land], week // 8 + week
	local function from(step: number, home: number): string
		return Lands.List[(here + 1 + step % 8) % LANDS + 1].homes[home]
	end
	return { from(week, half % 2 + 1), from(week + 3, (half + 1) % 2 + 3) }
end

function Calendar.visits(week: number, line: string): string?
	for _, row in Lands.List do
		if table.find(Calendar.guests(week, row.id), line) then
			return row.id
		end
	end
	return nil
end

function Calendar.champions(week: number): { { land: string, n: number } }
	local out = {}
	for n = 1, 3 do
		table.insert(out, { land = Lands.List[(week + 3 * (n - 1)) % LANDS + 1].id, n = n })
	end
	return out
end

return Calendar
