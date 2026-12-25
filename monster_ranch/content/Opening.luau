--!strict
--[[
	Opening: what of the game comes when (design/wild/NUMBERS.md 14, 16.8, 20). The only place with a date in it; who builds something that comes
	later asks here and keeps no date of its own. Pure: the same answer on the server and on every client.

	A day of the release begins at 15:00 UTC, day 0 is the Saturday the game opens. An "own day" is how many mornings (05:00 UTC, content/Calendar)
	ago somebody played for the first time: 0 on her first day. As long as ZERO is nil the game is not out, and everything that is built is open.

	  Opening.day(unix) -> n                         day of the release; ALWAYS as long as there is no date
	  Opening.open(id, unix, own?) -> boolean        is it there, for the world or, with own, for her? What stands in no row was there from the start
	  Opening.lacks(id, unix, own?) -> nil | "built" | "date" | "day" | need     the first thing that is missing (need: "step", "winners" ...)
	                                                 own = { day = own day, step = of her home, ..., guest = a friend takes her along }
	  Opening.next(unix, count?) -> { { id, at } }   what is still to come and built, the soonest first; at = unix. Empty without a date
	  Opening.lands(unix) -> { land }                unfolded in the world: for Lands.choose, before anything asks for a height
	  Opening.invite(unix, own) -> id | nil          the next large thing that calls HER now, one at a time (22.25): in the order of CALLS the first
	                                                 that is open for her and has not called yet, never sooner than CALM own days after the last one,
	                                                 two new lands APART own days from each other. What is not ready is passed over and calls later.
	                                                 own = as above; began = { [id] = own day it called her, or she joined in by herself };
	                                                 there = fn(id) -> boolean, optional: can she get there on this server.
	                                                 Who asks writes began[id] = own.day down in her save (systems/caps). It closes nothing
	  Opening.pretend(day?)                          specs, pictures, Studio: it is this day of the release, whatever the clock says; nil: the clock
]]

local Lands = require(script.Parent.Lands)

export type Row = {
	id: string,
	day: number, -- of the release
	own: number?, -- her own day from which on it is hers, too
	need: { [string]: number }?, -- what she has to have done: own[name] >= n
	guest: boolean?, -- whoever is taken along by a friend may come from her first day
	land: boolean?,
	built: boolean,
}
export type Own = { [string]: any }

local ZERO: number? = nil -- Saturday 15:00 UTC, the day the owner opens the game
local DAY = 86400
local APART = 7 -- own days between two new lands
local CALM = 3 -- own days between two invitations
local SETTLED = 5 -- own days before the first of them: until then her first evenings are full enough. care is small and may come sooner
local SOONER: { [string]: number } = { care = 2 }
-- In this order the large things call whoever starts later; whoever is there from the first day meets them on their Saturdays. Every row of
-- LIST stands here once (core/tests/Opening.spec).
local CALLS = {
	"care",
	"dusk",
	"raft",
	"night",
	"train",
	"small_cup",
	"painted",
	"warm",
	"dreams",
	"kites",
	"shops",
	"fluff",
	"plans",
	"clay",
	"foil",
	"film",
	"great_cup",
	"moon",
}

local LIST: { Row } = {
	-- D164 (25 Dec 2026): the first six Saturdays get the loud things, because after three full patches nothing large was left for days 8 to 23.
	-- D167 (design/wild/MORE.md): between them the other new ones, so that every week has two; whoever builds one sets built = true
	{ id = "care", day = 3, built = true }, -- a giant that needs a bath, a thorn out, breakfast
	{ id = "dusk", day = 7, built = true }, -- giants at dusk
	{ id = "raft", day = 10, built = false }, -- the hill that swims
	{ id = "night", day = 14, need = { step = 3 }, guest = true, built = true },
	{ id = "train", day = 17, built = false }, -- the suction train
	{ id = "painted", day = 21, land = true, built = false },
	{ id = "warm", day = 24, built = false }, -- all for one
	{ id = "small_cup", day = 28, own = 8, need = { winners = 3 }, built = true }, -- friends of hers who have won a fight
	{ id = "kites", day = 31, built = false },
	{ id = "dreams", day = 35, own = 15, guest = true, built = true },
	{ id = "fluff", day = 42, land = true, built = false },
	{ id = "shops", day = 49, need = { step = 5 }, built = false }, -- 49 and 56 (were 77): between two lands nothing large was left
	{ id = "plans", day = 56, built = false }, -- of the whole server
	{ id = "clay", day = 63, land = true, built = false },
	{ id = "foil", day = 84, land = true, built = false },
	{ id = "film", day = 105, land = true, built = false },
	{ id = "great_cup", day = 112, need = { small_cups = 3 }, built = true }, -- its week begins; the final is on day 119
	{ id = "moon", day = 126, land = true, built = false },
}

-- Who else comes over the horizon at dusk, every second week a new one (systems/dusk). They call nobody and stand in no calendar: dusk has
-- called already, and who it is one sees when the outline comes over the hill.
local GIANTS: { Row } = {
	{ id = "dusk_kitten", day = 14, built = true },
	{ id = "dusk_angler", day = 28, built = false }, -- the lamp fish that is afraid of the dark
	{ id = "dusk_kraken", day = 42, built = false }, -- eight arms and a very small hat
	{ id = "dusk_sheep", day = 56, built = false }, -- a heap of sheep under one coat
}

local Opening =
	{ ALWAYS = 9999, CALM = CALM, APART = APART, List = LIST, Calls = CALLS, ById = {} :: { [string]: Row } }
for _, list in { LIST, GIANTS } do
	for _, row in list do
		Opening.ById[row.id] = row
	end
end

local pretended: number? = nil

function Opening.pretend(day: number?)
	pretended = day
end

function Opening.day(unix: number): number
	if pretended then
		return pretended
	end
	return if ZERO then (unix - ZERO) // DAY else Opening.ALWAYS
end

function Opening.lacks(id: string, unix: number, own: Own?): string?
	local row = Opening.ById[id]
	if not row then
		return nil
	elseif not row.built then
		return "built"
	elseif Opening.day(unix) < row.day then
		return "date"
	elseif not own or row.guest and own.guest then
		return nil
	elseif (own.day or 0) < (row.own or 0) then
		return "day"
	end
	for name, n in row.need or {} do
		if (own[name] or 0) < n then
			return name
		end
	end
	return nil
end

function Opening.open(id: string, unix: number, own: Own?): boolean
	return Opening.lacks(id, unix, own) == nil
end

function Opening.next(unix: number, count: number?): { { id: string, at: number } }
	local list, today = {}, Opening.day(unix)
	for _, row in LIST do
		if row.built and row.day > today and #list < (count or 1) then
			table.insert(list, {
				id = row.id,
				at = if ZERO and not pretended then ZERO + row.day * DAY else unix + (row.day - today) * DAY,
			})
		end
	end
	return list
end

function Opening.lands(unix: number): { string }
	local list = table.clone(Lands.FIRST)
	for _, land in Lands.NEXT do
		if Opening.open(land, unix) then
			table.insert(list, land)
		end
	end
	return list
end

function Opening.invite(unix: number, own: Own): string?
	local last, land = -math.huge, -math.huge
	for id, day in own.began do
		last = math.max(last, day)
		if Opening.ById[id] and Opening.ById[id].land then
			land = math.max(land, day)
		end
	end
	if own.day < last + CALM then
		return nil
	end
	for _, id in CALLS do
		local row = Opening.ById[id]
		if
			not own.began[id]
			and own.day >= (SOONER[id] or SETTLED)
			and not (row.land and own.day < land + APART)
			and (not own.there or own.there(id))
			and Opening.open(id, unix, own)
		then
			return id
		end
	end
	return nil
end

return Opening
