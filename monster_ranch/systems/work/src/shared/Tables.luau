--!strict
--[[
	Tables: one place makes one work, each time (design/wild/home/WORK.md). How large its worker is decides which one, how long it takes and
	how much goes in. Pure: the server counts with it when somebody comes back, the phone draws the same, the lantern asks it for tomorrow.

		state = {
		  lamp   = hours the lamp at the gate still burns: only so long the crates are filled and new works begun
		  places = { [place] = { size, work = 0..1 how far it is, done = size of the finished one | nil, speed = 1.. } }
		  crate  = { fruit, flour, bale, stone }       armfuls
		  first  = true: the very first great one is there whenever she comes back, after FIRST hours
		}
		Tables.run(state, hours) -> { [place] = size }      changes `state`; what was finished meanwhile. In one go or in a hundred: the same
		Tables.later(state, hours) -> state, made           the same without touching it: what the thoughts show
		Tables.speed(notes, times) -> n                     notes 0..4, times = what rain and dynamo add
		Tables.helped(crew, spots) -> { [place] = times }, copied        crew, spots = { [place] = { x, z } }
		Tables.gold(from, to, things) -> "near" | "down" | "way" | nil       why the line between two places is golden
		Tables.pegs(state, line, copied?) -> { { id, uses } }       small ones go on the line where a peg is free (changes both), the rest
		                                                    stays on its table; copied = the place whose sets come out twice
		Tables.wake(state, place)                           its great work was used, shrunk or put away: she goes on
		Tables.round(row) -> "done" | "hour" | false        somebody has played a round with her (Rounds)
		Tables.resize(state, place, size)                   she is another size now: the hours she has worked count, not how far she was
		Tables.room(good, state) -> armfuls                 so much its crate holds
		Tables.fits(size, free) -> size                     the largest she can have with so many lights

	The press is filled like a raw place and fed like a maker: one bale, one stone. Without bales she picks them herself: half as many.

	A finished great one (house, hill) has the lights of whoever made it: she sleeps on it and fills no crate either.
	If what she needs is not there she goes and picks it herself, which takes twice as long. Nothing ever stands still or spoils.
]]
local Content = game:GetService("ReplicatedStorage").Content
local Big = require(Content.Big)
local Works = require(Content.Works)
local Rounds = require(script.Parent.Rounds)

export type Row = { size: number, work: number, done: number?, speed: number? }
export type State = {
	lamp: number,
	places: { [string]: Row },
	crate: { [string]: number },
	first: boolean?,
}
export type Spot = { x: number, z: number, y: number? }

local Tables = {}

Tables.TIME = { 1 / 3, 2 / 3, 3, 8 } -- hours for one work
Tables.NEED = { 1, 3, 8, 20 } -- armfuls from each crate it needs
Tables.PACE = { 1, 2, 5, 12 } -- armfuls an hour into a crate
Tables.PEGS = { 3, 2 } -- of one kind on the line: three fine things, two sets
-- The weather in which a place works a note quicker: whoever stands as a hill in this land can wring it out of a cloud (CLOUDS.md).
Tables.WEATHER = {
	garden = "rainbow", -- sun after rain
	rain = "rainbow",
	dye = "rainbow",
	mill = "ember", -- ash wind
	oven = "ember",
	dynamo = "thunder",
	collector = "thunder",
	press = "frost",
	fetch = "golden",
	post = "comet",
	tower = "aurora",
	copier = "prism",
}
Tables.NOTE, Tables.NOTES = 0.25, 4
Tables.FIRST = 2 -- hours
Tables.BESIDE = 28 -- studs
Tables.DOWN = 2 -- studs
Tables.WAY = 6 -- studs from the line
Tables.GIVES = { garden = "fruit", mill = "flour", fetch = "bale", press = "stone" }
Tables.TAKES = { oven = { "fruit", "flour" }, press = { "bale" }, dye = { "bale" } }
Tables.HELPS = {
	rain = { near = 1, times = 2, only = "garden" },
	dynamo = { near = 2, times = 1.5 },
	copier = { near = 1 },
}
Tables.ROLLS =
	{ slide = true, spring = true, seesaw = true, trampoline = true, fountain = true, bellows = true }

local NONE: { string } = {}
local TINY = 1e-9

local function speedOf(row: Row): number
	return row.speed or 1
end

local function asleep(row: Row): boolean
	return row.done ~= nil and row.done >= 2
end

-- A crate holds what its giver brings in one and a half lamps, and never less than a hill's hunger.
function Tables.room(good: string, state: State): number
	if good == "stone" then
		return math.huge -- they stack up in the wall
	end
	local most = 0
	for place, row in state.places do
		if Tables.GIVES[place] == good then
			most = Tables.PACE[row.size + 1] * 18
		end
	end
	return math.max(most, 24)
end

--[[
	Between two events everything runs evenly, so one can jump from event to event. An event: a work is finished, a crate is empty or
	full, the lamp goes out. At an empty crate that is still being filled she works from it as much as comes in and picks the rest.
]]
local function flows(state: State): ({ [string]: number }, { [string]: number })
	local crate, lit = state.crate, state.lamp > TINY
	local into: { [string]: number }, want: { [string]: number }, share: { [string]: number } = {}, {}, {}
	local busy: { [string]: boolean } = {}
	for place, row in state.places do
		busy[place] = row.done == nil and (lit or row.work > 0)
		if busy[place] then
			local rate = Tables.NEED[row.size + 1] * speedOf(row) / Tables.TIME[row.size + 1]
			for _, good in Tables.TAKES[place] or NONE do
				want[good] = (want[good] or 0) + rate
			end
		end
		if lit and not asleep(row) then
			local rate = Tables.PACE[row.size + 1] * speedOf(row)
			if place == "press" then
				want.bale = (want.bale or 0) + rate
			elseif Tables.GIVES[place] then
				into[Tables.GIVES[place]] = rate
			end
		end
	end
	for good, much in want do
		share[good] = if (crate[good] or 0) > TINY then 1 else math.min(1, (into[good] or 0) / much)
	end
	local grow, net: { [string]: number } = {}, table.clone(into)
	for place, row in state.places do
		if busy[place] then
			local fed = 1
			for _, good in Tables.TAKES[place] or NONE do
				fed = math.min(fed, share[good])
			end
			local pace = speedOf(row) / Tables.TIME[row.size + 1]
			grow[place] = pace * (0.5 + 0.5 * fed)
			for _, good in Tables.TAKES[place] or NONE do
				net[good] = (net[good] or 0) - Tables.NEED[row.size + 1] * pace * fed
			end
		end
		if place == "press" and lit and not asleep(row) then
			local rate, fed = Tables.PACE[row.size + 1] * speedOf(row), share.bale or 0
			net.bale = (net.bale or 0) - rate * fed
			net.stone = rate * (0.5 + 0.5 * fed)
		end
	end
	for good, rate in net do
		if rate > 0 and (crate[good] or 0) >= Tables.room(good, state) - TINY then
			net[good] = 0
		end
	end
	return grow, net
end

function Tables.run(state: State, hours: number): { [string]: number }
	local made: { [string]: number } = {}
	local left = math.max(0, hours)
	if state.first and left >= Tables.FIRST then
		for place, row in state.places do
			if row.size >= 2 and not row.done then
				row.work, row.done = 0, row.size
				made[place] = row.size
				state.first = nil
			end
		end
	end
	for _ = 1, 400 do -- a few dozen at the most: each place finishes once, each crate turns a few times
		if left <= TINY then
			break
		end
		local grow, net = flows(state)
		local step = left
		if state.lamp > TINY then
			step = math.min(step, state.lamp)
		end
		local moves = false
		for place, rate in grow do
			moves = true
			step = math.min(step, (1 - state.places[place].work) / rate)
		end
		for good, rate in net do
			local has = state.crate[good] or 0
			if rate < -TINY then
				moves = true
				step = math.min(step, has / -rate)
			elseif rate > TINY then
				moves = true
				step = math.min(step, (Tables.room(good, state) - has) / rate)
			end
		end
		if not moves then
			state.lamp = math.max(0, state.lamp - left)
			break
		end
		step = math.max(step, TINY)
		left -= step
		state.lamp = math.max(0, state.lamp - step)
		for good, rate in net do
			local now = (state.crate[good] or 0) + rate * step
			state.crate[good] = if now < 1e-7 then 0 else math.min(now, Tables.room(good, state))
		end
		for place, rate in grow do
			local row = state.places[place]
			row.work += rate * step
			if row.work >= 1 - 1e-7 then
				row.work, row.done = 0, row.size
				made[place] = row.size
			end
		end
	end
	return made
end

function Tables.later(state: State, hours: number): (State, { [string]: number })
	local copy: State =
		{ lamp = state.lamp, places = {}, crate = table.clone(state.crate), first = state.first }
	for place, row in state.places do
		copy.places[place] = table.clone(row)
	end
	return copy, Tables.run(copy, hours)
end

function Tables.speed(notes: number, times: number?): number
	return (1 + Tables.NOTE * math.clamp(notes, 0, Tables.NOTES)) * (times or 1)
end

local function apart(a: Spot, b: Spot): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

function Tables.helped(crew: { [string]: any }, spots: { [string]: Spot }): ({ [string]: number }, string?)
	local times: { [string]: number }, copied: string? = {}, nil
	for id, helps in Tables.HELPS :: { [string]: any } do
		local me = spots[id]
		if me and crew[id] then
			local list = {}
			for other, spot in spots do
				local far = apart(me, spot)
				if
					other ~= id
					and crew[other]
					and not Tables.HELPS[other]
					and (not helps.only or helps.only == other)
					and far <= Tables.BESIDE
				then
					table.insert(list, { id = other, far = far })
				end
			end
			table.sort(list, function(a, b)
				return if a.far ~= b.far then a.far < b.far else a.id < b.id
			end)
			for n = 1, math.min(helps.near, #list) do
				if id == "copier" then
					copied = list[n].id
				else
					times[list[n].id] = (times[list[n].id] or 1) * helps.times
				end
			end
		end
	end
	return times, copied
end

function Tables.gold(from: Spot, to: Spot, things: { { act: string, x: number, z: number } }?): string?
	local far = apart(from, to)
	if far <= Tables.BESIDE then
		return "near"
	elseif (from.y or 0) - (to.y or 0) >= Tables.DOWN then
		return "down"
	end
	for _, thing in things or {} do
		if Tables.ROLLS[thing.act] then
			local along = ((thing.x - from.x) * (to.x - from.x) + (thing.z - from.z) * (to.z - from.z))
				/ far ^ 2
			along = math.clamp(along, 0, 1)
			local x, z = from.x + (to.x - from.x) * along, from.z + (to.z - from.z) * along
			if (thing.x - x) ^ 2 + (thing.z - z) ^ 2 <= Tables.WAY ^ 2 then
				return "way"
			end
		end
	end
	return nil
end

function Tables.pegs(
	state: State,
	line: { [string]: number },
	copied: string?
): { { id: string, uses: number } }
	local list = {}
	local function hang(place: string, done: number?): boolean
		if not done or done >= 2 then
			return false
		end
		local work = Works.At[place][done]
		local uses, has = work.uses or 1, line[work.id] or 0
		local most = Tables.PEGS[done + 1] * uses
		if has + uses > most then
			return false
		end
		local now = math.min(most, has + (if place == copied and done == 1 then 2 * uses else uses))
		line[work.id] = now
		table.insert(list, { id = work.id, uses = now - has })
		return true
	end
	for place, row in state.places do
		if hang(place, row.done) then
			row.done = nil
		end
	end
	local left: { [string]: number } = (state :: any).left or {}
	for place, done in table.clone(left) do -- nobody works there any more, but it still lies there
		if hang(place, done) then
			left[place] = nil
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id -- the same order here and there
	end)
	return list
end

function Tables.wake(state: State, place: string)
	local row = state.places[place]
	if row and row.done then
		row.done, row.work, (row :: any).helps = nil, 0, nil
	end
end

-- Somebody has played a round with her: something small is finished on the spot, something great an hour sooner, three at most.
function Tables.round(row: any): "done" | "hour" | false
	if row.done then
		return false
	elseif row.size <= 1 then
		row.work, row.done = 0, row.size
		return "done"
	elseif (row.helps or 0) >= Rounds.HELPS then
		return false
	end
	row.helps = (row.helps or 0) + 1
	row.work = math.min(0.9999, row.work + 1 / Tables.TIME[row.size + 1])
	return "hour"
end

function Tables.resize(state: State, place: string, size: number)
	local row = state.places[place]
	if row and row.size ~= size then
		if not row.done then -- a finished one stays what it is, whatever becomes of her
			row.work = math.min(0.99, row.work * Tables.TIME[row.size + 1] / Tables.TIME[size + 1])
		end
		row.size = size
	end
end

function Tables.fits(size: number, free: number): number
	while size > 0 and Big.cost(size) > free do
		size -= 1
	end
	return size
end

return Tables
