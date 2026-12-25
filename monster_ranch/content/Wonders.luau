--!strict
--[[
	Wonders: once a week the land itself does something (design/wild/CALENDAR.md 2). The scene belongs to the land; when it begins is said here,
	for all lands at once, so that no two great things fall together. Lane hills.

	On its day a wonder comes after every third gong, HOUR (57 minutes) after the last one: whoever always plays at the same time
	meets it too (D169, core/tests/Clock.spec). In the middle between two it comes as well when somebody is there who has not seen it this week and
	has been playing for four minutes. Never two closer together than that. Where two lands share a day they take turns. As long as
	the land of a day is folded, or its scene is not built, the open ones take turns, day by day: there is a wonder on every evening.

	  Wonders.List, ById         { id = land, day = 0 (Monday) to 6, long = seconds, built, x, z, r }      its middle, from the middle of the land
	  Wonders.of(day) -> { land }                            day = Calendar.day(unix)
	  Wonders.plan(now, last, lacks) -> land | nil, at       the server asks every second; last = when the last one began, lacks = { [land] = how
	                                                         many have not seen it }. So long before it begins as everybody is told
	  Wonders.ready(land) -> boolean                         its scene is built and the land is open
	  Wonders.soon(now) -> seconds                           until the next time, or the middle between two, one of them may begin on
	  Wonders.set(state)                                     hills, both sides: { land, at, till } | false (global.Hills.wonder). Also one that somebody has
	                                                         pulled out of the land with its cord (Hills, server/Marvel)
	  Wonders.at(land, unix) -> began | nil                  for the scenes: from the moment it is told until it is over; may lie ahead
	  Wonders.Force(land, at?)                               for pictures and specs; nil = as it is
]]

local Calendar = require(script.Parent.Calendar)
local Lands = require(script.Parent.Lands)

export type Row = {
	id: string,
	day: number,
	long: number,
	built: boolean,
	x: number,
	z: number,
	r: number,
}
export type State = { land: string, at: number, till: number }

local GONG = 1140 -- systems/hills Config.EVERY
local HOUR, HALF = 3 * GONG, 3 * GONG / 2
local FIRST = 540 -- so long after a gong was due: it has slept again for two minutes, and the next one is far

local Wonders = {
	HOUR = HOUR, -- seconds from one to the next
	FIRST = FIRST, -- they begin at n * HOUR + FIRST, unix time
	NOTICE = 300, -- seconds before it one sees it coming
	SHORT = 120, -- the same in the middle between two
	PLAYED = 240, -- so long somebody has to be here before it comes for her
	SEEN = 45, -- seconds in its land, and one has seen it
}

local function row(id: string, day: number, long: number, x: number?, z: number?, r: number?): Row
	return { id = id, day = day, long = long, built = x ~= nil, x = x or 0, z = z or 0, r = r or 300 }
end

local List: { Row } = {
	row("fluff", 0, 720),
	row("jelly", 1, 480, 0, 0, 322), -- the Long Breath (systems/jelly Clock)
	row("clay", 2, 720),
	row("film", 3, 720),
	row("painted", 4, 720),
	row("foil", 4, 720),
	row("toon", 5, 720, 0, 20, 225), -- the dog gets up (systems/land Dog)
	row("plush", 5, 450, -530, 0, 104), -- the game is over (systems/plush Seek)
	row("moon", 6, 900),
}
Wonders.List = List

local ById: { [string]: Row } = {}
for _, one in List do
	ById[one.id] = one
end
Wonders.ById = ById

local function ready(id: string): boolean
	return ById[id].built and Lands.open(id)
end

function Wonders.ready(id: string): boolean
	return ById[id] ~= nil and ready(id)
end

function Wonders.of(day: number): { string }
	local list = {}
	for _, one in List do
		if one.day == (day + 3) % 7 and ready(one.id) then -- the first day of 1970 was a Thursday
			table.insert(list, one.id)
		end
	end
	if #list == 0 then
		local open = {}
		for _, land in Lands.List do
			if ready(land.id) then
				table.insert(open, land.id)
			end
		end
		if #open > 0 then
			list[1] = open[day % #open + 1]
		end
	end
	return list
end

function Wonders.soon(now: number): number
	return HALF - (now - FIRST) % HALF
end

function Wonders.plan(now: number, last: number, lacks: { [string]: number }): (string?, number)
	local left = Wonders.soon(now)
	local at = now + left
	local share = (at - FIRST) % HOUR
	local full = share < 1 or share > HOUR - 1
	if left > (if full then Wonders.NOTICE else Wonders.SHORT) or at - last < HALF - 1 then
		return nil, at
	end
	local list = Wonders.of(Calendar.day(at))
	if #list == 0 then
		return nil, at
	elseif full then
		return list[math.floor((at - FIRST) / HOUR + 0.5) % #list + 1], at
	end
	local best: string?, most = nil, 0
	for _, land in list do
		if (lacks[land] or 0) > most then
			best, most = land, lacks[land]
		end
	end
	return best, at
end

local state: State? = nil
local forced: State? = nil

function Wonders.set(now: State | false | nil)
	state = now or nil
end

function Wonders.Force(land: string?, at: number?)
	forced = if land then { land = land, at = at or 0, till = (at or 0) + ById[land].long } else nil
end

function Wonders.at(land: string, unix: number): number?
	local one = forced or state
	return if one and one.land == land and unix < one.till then one.at else nil
end

return Wonders
