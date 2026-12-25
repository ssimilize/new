--[[
	Pull: where the next thing worth seeing is, for somebody who stands about (it is never said, only looked at: client/Spark).

		Pull.where(state) -> { id, x, z } | nil
		    state = { seen, hearts, at = { x, z }, open = global.Tasks.open, paid = profile.Tasks.done, day, site = { x, z }?,
		              hill = { x, z }?, step = how far the story of Toon is, print = found,
		              cloud = { x, z, y }? the nearest, while she is as big as a hill,
		              cap = { id, x, z }? that hangs for her today, caps = profile.Caps: who of the tasks is still asleep for her,
		              body = 2 | 3? what she can be for a while with lights that are not hers: a house, a hill,
		              hands = { what her hands did last, before that } (Pull.after),
		              sewn = profile.Story.sewn, need = hearts until the Hill of the land she is in may be called, friends = { [land] = true }
		              whose Hill is her friend already, shown = { [id] = so often it was offered }: after LEAD.most it is something else's turn,
		              lamps = { lit = lights of her home, giant = 0..3 }, wild = { { line, x, z, size } } near by, book = profile.Friends.book,
		              waits = something waits at her ranch and she has not been there since? (the name of a guest: nothing but he),
		              came = { land id }? (new this morning),
		              company = { [who] = true }: guests and new families it has flown to today, got = hearts she has got today
		              (NUMBERS.md 22, SIM.md: one of them a day, the next one after a heart),
		              cord = { x, z }? of a land whose ten hearts she has (or all who are here together), which she has not pulled today and has not been shown today,
		              shows = Pull.shows(..),
		              quiet = seconds since something was new to her (Pull.known), first = { { id, x, z } }? rows of content/Firsts that
		              she could do now and never has (session.Story.first; away = true: in another land), sun = Firsts.sun(now) }
		    id = the step of the first evening it belongs to, or: hill, cloud, wants, cap, new, home, stones, cord, came, lamp, pants, stolen,
		    champion, print, show, task, over; whom = the guest or family, for state.company
		Pull.shows(wonder, seen, dusk, met) -> { { id, x, z } }
		    global.Hills.wonder, profile.Hills.wonders, global.Dusk.now, profile.Dusk.met: what happens just now and she has never seen

		Pull.marks({ seen, at, cap, blankets }) -> { today = { icon, x, z }?, week = { icon, x, z }? }
		    the two marks that stand on the screen (NUMBERS.md 21.5; the third, for now, is the light itself): the cap over the land,
		    and the blanket with the fewest knots or the hem of the land that unfolds next
		Pull.new(state) -> { id = "new", x, z, what } | nil      the nearest she has never done: a kind of play that is awake, a family that
		    is not in her book, a row of `first`; with nothing of that around her what lies in another land: the ranch of somebody else, a
		    lawn, the Hill that wakes next, a family. what = "race", "wild budling", "stalk", "hill g_plush_1": counts by itself in `shown`
		Pull.known(state) -> n      how many things she knows. It has changed: something was new
		Pull.lamp(state) -> row of state.wild | nil      whose family would light one of the last dark lamps
		Pull.borrowed(loans, free, size, now) -> 2 | 3 | nil      loans = session.Big.loans: the body that makes possible, if it is a large one
		Pull.wants(task) -> size | nil        exactly this body solves it: a house for the footbridge, a hill for the view (systems/tasks)

		Pull.waits({ eggs, morning, guests, sack }, now) -> { [name] = true }
		    what waits at her ranch: a ripe egg, finished work, a guest with a present, somebody in a sack

		Pull.verb(topic, what) -> string | nil      what her hands did, in one word, when this was told on the bus: a kind of task says it
		    itself (KINDS verb: fit, steer, look, carry ..); fight, build, hill, leap, cloud and show are words of their own
		Pull.after(hands, verb) -> hands            and now this
		Pull.tired(hands) -> verb | nil             done twice in a row: a third one only if nothing else stands within Config.LEAD.tired

		Pull.sight(state, reach) -> { { id, x, z, far } }
		    everything that pulls within so many studs, nearest first. After any end it should be three (scripts/evening counts)

	What is happening now comes first (an old one is awake; she is a hill herself and could play with a cloud; borrowed lights burn, and the nearest thing that needs just that body stands there), then the cap over the land,
	then, when nothing has been new for a minute, what she has never done, then the first evening in its order, then what waits at home, the three stones when the land is happy enough, its cord, the land
	with a new family, somebody whose family would light one of the last dark lamps on the giant's collar, then what the Baron did, a champion who takes her seriously by now, the footprint, and what is open near by: first
	what still has a heart of the land in it, for somebody who follows the light from thing to thing calls a Hill on her second evening;
	without one a giant at dusk or a wonder that she has never seen, and then whatever is awake. It never asks for silver.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Hearts = require(ReplicatedStorage.Content.Hearts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Config = require(script.Parent.Config)
local Rules = require(script.Parent.Rules)

local Pull = {}

local AWAKE = 1500 -- an old one further away than that is not for now
local SEE = 900 -- and of tasks only what lies in this land or the next

local SLEEPS = Firsts.kinds()

-- Would she get something for it now: not solved, not paid today, awake for her, and no footprint of hers that is still filling.
local function free(state: any, id: string, row: any): boolean
	local print = (state.ponds or {})[id]
	if print and (print.full or 0) < 10 then
		return false
	end
	local caps = state.caps
	local asleep = caps
		and SLEEPS[row.kind]
		and not (caps.been or {})[row.kind]
		and not (caps.woken or {})[row.kind]
	return not row.till and not asleep and (state.paid or {})[id] ~= (state.day or -1)
end

local OWN = { -- [topic] = what her hands did
	["Ring.Over"] = "fight",
	["Home.Placed"] = "build",
	["Hills.Over"] = "hill",
	["Leap.Landed"] = "leap",
	["Clouds.Made"] = "cloud",
	["Work.Shown"] = "show",
}
Pull.TOPICS =
	{ "Tasks.Done", "Ring.Over", "Home.Placed", "Hills.Over", "Leap.Landed", "Clouds.Made", "Work.Shown" }

local function verbOf(kind: string): string
	local row = (require(ReplicatedStorage.Systems.Tasks.Config) :: any).KINDS[kind]
	return row and row.verb or kind
end

function Pull.verb(topic: string, what: any): string?
	if topic == "Tasks.Done" then
		return what and what.kind and verbOf(what.kind)
	end
	return OWN[topic]
end

function Pull.after(hands: any, verb: string): { string }
	return { verb, hands and hands[1] }
end

function Pull.tired(hands: any): string?
	return if hands and hands[1] == hands[2] then hands[1] else nil
end

local OWNS: { [string]: { [string]: boolean } } = (require(ReplicatedStorage.Systems.Tasks.Config) :: any).OWN
	or {}

local function bits(state: any, land: string): number
	return state.sewn and state.sewn[land] or 0
end

-- Is there still a piece of the patch in it, for her?
local function gives(state: any, id: string, row: any): boolean
	local kind = (require(ReplicatedStorage.Systems.Tasks.Config) :: any).KINDS[row.kind]
	local sew = kind and kind.sew
	if not sew or not state.sewn then
		return false
	end
	local land = Lands.at(row.x, row.z)
	if sew == "game" and not (OWNS[land] or {})[row.kind] then
		return false -- this heart is only in the games that no other land has
	end
	local has = bits(state, land)
	local count = if sew == "hole" then 6 elseif sew == "wrong" then 3 else 0
	if count == 0 then
		return not Hearts.has(has, sew)
	elseif (state.paid or {})[id] then
		return false -- each hole has its own piece, and she has been through this one
	end
	for n = 1, count do
		if not Hearts.has(has, sew .. n) then
			return true
		end
	end
	return false
end

-- She has looked there often enough and did not go: then it is something else's turn.
local function fresh(state: any, id: string): boolean
	return (state.shown and state.shown[id] or 0) < Config.LEAD.most
end

-- A guest or a new family is always the quickest thing to get; whoever has a quarter of an hour a day would never wake a Hill.
local function welcome(state: any, who: string): boolean
	local company, n = state.company or {}, 0
	for _ in company do
		n += 1
	end
	return company[who] == true or n <= (state.got or 0)
end

-- The kinds of play she has done, on whatever day. A place that is not in the world just now says nothing.
local function done(state: any): { [string]: boolean }
	local kinds = {}
	for id in state.paid or {} do
		local row = (state.open or {})[id]
		if row then
			kinds[row.kind] = true
		end
	end
	for id in state.caps and state.caps.woken or {} do
		kinds[id] = true
	end
	return kinds
end

local function families(state: any): { [string]: boolean }
	local has = {}
	for page in state.book or {} do
		has[string.match(page, "^(.+)_") or page] = true
	end
	return has
end

function Pull.known(state: any): number
	local n = 0
	for _, list in { done(state), families(state), state.seen or {} } do
		for _ in list do
			n += 1
		end
	end
	for _, bits_ in state.sewn or {} do
		n += 100 * bits_ -- every piece is another bit: a changed number is something new
	end
	return n
end

function Pull.new(state: any): any
	local best, least = nil, SEE
	local function look(what: string, at: any, reach: number)
		local far = math.sqrt((at.x - state.at.x) ^ 2 + (at.z - state.at.z) ^ 2)
		if far < math.min(least, reach) and fresh(state, "new " .. what) then
			best, least = { id = "new", what = what, x = at.x, z = at.z }, far
		end
	end
	local kinds, has = done(state), families(state)
	for id, row in state.open or {} do
		if not kinds[row.kind] and free(state, id, row) then
			look(row.kind, row, SEE)
		end
	end
	for _, row in state.first or {} do
		if not kinds[row.id] and not row.away then
			look(row.id, row, SEE)
		end
	end
	-- Nothing new is awake: then to somebody who sleeps, whom she can stamp awake. That uses up the next sunrise, so only one ahead.
	if not best and state.sun and state.caps and (state.caps.sun or 0) <= state.sun then
		for _, row in state.open or {} do
			if SLEEPS[row.kind] and not kinds[row.kind] and not row.till then
				look(row.kind, row, SEE)
			end
		end
	end
	-- A family that does not live with her yet is only perhaps a new face: when there is nothing else, and once.
	for _, row in if best then {} else state.wild or {} do
		local what = "wild " .. row.line
		if
			not has[row.line]
			and row.size <= 2
			and not row.only
			and not (state.shown or {})["new " .. what]
			and welcome(state, what)
		then
			look(what, row, SEE)
		end
	end
	-- And when there is nothing at all, over the hills and far away.
	if not best then
		least = math.huge
		for _, row in state.first or {} do
			local line = string.match(row.id, "^wild (.+)$")
			if
				row.away
				and not kinds[row.id]
				and not (line and (has[line] or not welcome(state, row.id)))
			then
				look(row.id, row, math.huge)
			end
		end
	end
	if best and string.sub(best.what, 1, 5) == "wild " then
		best.whom = best.what
	end
	return best
end

function Pull.shows(wonder: any, seen: any, dusk: any, met: any): { any }
	local list = {}
	if wonder and not (seen or {})[wonder.land] then
		local row = (require(ReplicatedStorage.Content.Wonders) :: any).ById[wonder.land]
		local land = Lands.ById[wonder.land]
		table.insert(list, { id = "wonder " .. wonder.land, x = land.x + row.x, z = land.z + row.z })
	end
	if dusk and not (met or {})[dusk.giant] then
		local stand = (require(ReplicatedStorage.Systems.Dusk.Config) :: any).Stands[dusk.land]
		if stand then
			table.insert(list, { id = "giant " .. dusk.giant, x = stand.x, z = stand.z })
		end
	end
	return list
end

local function show(state: any): any
	local best, least = nil, AWAKE
	for _, one in state.shows or {} do
		local far = math.sqrt((one.x - state.at.x) ^ 2 + (one.z - state.at.z) ^ 2)
		if far < least and fresh(state, "show") then
			best, least = one, far
		end
	end
	return best
end

-- The nearest open task, and true if a heart is in it; hole = only mouse holes (true) or only the others (false); body = only what wants exactly this one.
local function task(state: any, hole: boolean?, body: number?): (any, boolean?)
	local best, least = nil, SEE
	local other, near = nil, Config.LEAD.tired -- the nearest that asks something else of her hands
	local tired = Pull.tired(state.hands)
	local heart, close = nil, SEE
	for id, row in state.open or {} do
		local mouse = row.kind == "hole"
		if
			free(state, id, row)
			and (hole == nil or hole == mouse)
			and (body == nil or Pull.wants(id) == body)
		then
			local far = math.sqrt((row.x - state.at.x) ^ 2 + (row.z - state.at.z) ^ 2)
			if far < least then
				best, least = row, far
			end
			if hole == nil and body == nil and far < close and gives(state, id, row) then
				heart, close = row, far
			end
			if tired and far < near and verbOf(row.kind) ~= tired then
				other, near = row, far
			end
		end
	end
	if heart and not (other and verbOf(heart.kind) == tired) then
		return heart, true
	end
	return other or best
end

local function deed(state: any): any
	if state.step < 5 then
		if not fresh(state, "pants") then
			return nil, ""
		end
		return if state.step == 4 or state.hearts >= Config.TOON.HEARTS then Config.WASHING else nil, "pants"
	elseif state.step == 5 then
		return if fresh(state, "stolen") then Config.TOON.STOLEN else nil, "stolen"
	end
	return nil, ""
end

-- The land is happy enough, and the one who lies there as its hill is no friend yet: three wet stones, three notes.
local function stones(state: any, land: string): any
	if not state.need or Hearts.count(bits(state, land)) < state.need or (state.friends or {})[land] then
		return nil
	end
	local Hills = ReplicatedStorage.Systems.Hills
	local C, Event = require(Hills.Config) :: any, require(Hills.Event) :: any
	for _, row in C.Rows do
		if row.land == land and row.friend then
			local x, z = Event.world(row, C.STONES[2][1], C.STONES[2][2])
			return { x = x, z = z }
		end
	end
	return nil
end

-- The giant has opened his eye, and one or a few of the eight lamps on his collar are dark: the nearest wild one that would light one.
-- Families from under the cloud do not: their light is still at home (Friends:Families).
local FEW = 3
function Pull.lamp(state: any): any
	local lamps = state.lamps
	local all = lamps and (require(ReplicatedStorage.Systems.Home.Config) :: any).GIANT.lights
	if not all or not state.seen.eye or lamps.giant > 0 or lamps.lit >= all or lamps.lit < all - FEW then
		return nil
	end
	local has = families(state)
	local best, least = nil, SEE * SEE
	for _, row in state.wild or {} do
		local line = Lines.ById[row.line]
		local far = (row.x - state.at.x) ^ 2 + (row.z - state.at.z) ^ 2
		if line and not has[row.line] and Lands.open(line.world) and row.size <= 2 and far < least then
			best, least = row, far
		end
	end
	return best
end

-- The nearest champion of this land who takes her seriously and has not lost to her yet.
local function champion(state: any, land: string): any
	local has, best, least = bits(state, land), nil, math.huge
	local hearts = Hearts.count(has)
	local Cast, Spots =
		require(ReplicatedStorage.Systems.Folk.Cast) :: any,
		require(ReplicatedStorage.Systems.Land.Spots) :: any
	for _, spot in if state.sewn then Spots.of(land, "champion") else {} do
		local who = Cast.Champions[spot.id]
		if who and hearts >= who.hearts and not Hearts.has(has, "champion" .. who.n) then
			local far = (spot.x - state.at.x) ^ 2 + (spot.z - state.at.z) ^ 2
			if far < least then
				best, least = spot, far
			end
		end
	end
	return best
end

local WAYS: { [string]: (any) -> any } = {
	bridge = function()
		return Config.BRIDGE
	end,
	friend = function()
		return Config.BRIDGE
	end,
	touch = function()
		return Config.BANK
	end,
	gap = function(state)
		return task(state, false)
	end,
	hole = function(state)
		return task(state, true)
	end,
	pocket = function()
		return Config.WASHING
	end,
	place = function(state)
		return state.site
	end,
	work = function(state)
		return state.site
	end,
	eye = function(state)
		return state.site
	end,
	giant = function(state)
		return deed(state)
	end,
}

local wanted: { [string]: number }?
function Pull.wants(id: string): number?
	if not wanted then
		local Tasks = ReplicatedStorage.Systems.Tasks
		local Config, Fit, Rules =
			require(Tasks.Config) :: any, require(Tasks.Fit) :: any, require(Tasks.Rules) :: any
		local list: { [string]: number } = {}
		for _, place in Rules.places() do
			local size = if place.kind == "bridge"
				then Fit.needs(place.wide)
				elseif place.kind == "lookout" then 3
				elseif place.kind == "cork" then 2
				else nil
			local problem = Config.PROBLEMS[place.problem or ""]
			for _, point in problem and problem.points or {} do
				size = math.max(
					size or 0,
					point.size or point.least or point.lights and Big.sizeOf(point.lights) or 0
				)
			end
			list[place.id] = size
		end
		wanted = list
	end
	return (wanted :: any)[id]
end

function Pull.borrowed(loans: any, spare: number, size: number, now: number): number?
	for _, loan in loans or {} do
		if (loan.n or 0) > 0 and (not loan.back or loan.back > now) then
			local body = math.max(size, Big.sizeOf(Big.cost(size) + math.max(spare, 0)))
			return if body >= 2 then body else nil
		end
	end
	return nil
end

function Pull.waits(has: any, now: number): { [string]: boolean }
	local out = {}
	for id, egg in has.eggs or {} do
		if type(egg) == "table" and egg.bed and now >= (egg.till or math.huge) then
			out["egg " .. id] = true
		end
	end
	for name, guest in has.guests or {} do
		if type(guest) == "table" and guest.gift then
			out["gift " .. name] = true
		end
	end
	if has.morning then
		out.work = true
	end
	if has.sack then
		out.sack = true
	end
	return out
end

function Pull.where(state: any): any
	local function to(id: string, at: any): any
		return at and { id = id, x = at.x, z = at.z }
	end
	if state.hill and state.seen.friend then
		local far = math.sqrt((state.hill.x - state.at.x) ^ 2 + (state.hill.z - state.at.z) ^ 2)
		if far < AWAKE then
			return to("hill", state.hill)
		end
	end
	if state.cloud then
		return { id = "cloud", x = state.cloud.x, z = state.cloud.z, y = state.cloud.y }
	end
	if state.body and state.seen.touch then
		local thing = task(state, nil, state.body)
		if thing then
			return to("wants", thing)
		end
	end
	if state.cap then
		return to("cap", state.cap)
	end
	if state.seen.place and (state.quiet or 0) >= Config.LEAD.dull then
		local one = Pull.new(state)
		if one then
			return one
		end
	end
	for _, id in Rules.wishes(state.seen, #Config.STEPS) do
		local way = WAYS[id]
		local found = to(id, way and way(state))
		if found then
			return found
		elseif id == "mama" or id == "horse" then
			return nil -- she is in a film, or the hand shows it
		end
	end
	local guest = if type(state.waits) == "string" then state.waits else nil
	if state.waits and state.site and (not guest or welcome(state, guest)) then
		return { id = "home", x = state.site.x, z = state.site.z, whom = guest }
	end
	local here = Lands.at(state.at.x, state.at.z)
	local call = fresh(state, "stones") and here and stones(state, here)
	if call then
		return to("stones", call)
	end
	if state.cord then
		return to("cord", state.cord)
	end
	local new, least = nil, math.huge
	for _, id in state.came or {} do
		local land = Lands.ById[id]
		local far = math.sqrt((land.x - state.at.x) ^ 2 + (land.z - state.at.z) ^ 2)
		if far < least and Lands.at(state.at.x, state.at.z) ~= id and welcome(state, "came " .. id) then
			new, least = land, far
		end
	end
	if new then
		return { id = "came", x = new.x, z = new.z, whom = "came " .. new.id }
	end
	local dark = fresh(state, "lamp") and Pull.lamp(state)
	if dark and welcome(state, "wild " .. dark.line) then
		return { id = "lamp", x = dark.x, z = dark.z, whom = "wild " .. dark.line }
	end
	local at, why = deed(state)
	if at then
		return to(why, at)
	end
	at = fresh(state, "champion") and here and champion(state, here)
	if at then
		return to("champion", at)
	elseif state.hearts >= Config.PRINT and not state.print and fresh(state, "print") then
		return to("print", Config.LAKE)
	end
	local open, heart = task(state)
	at = not heart and show(state)
	if at then
		return to("show", at)
	elseif open then
		return to("task", open)
	end
	-- Nothing is left here: over the nearest border.
	local land = Lands.ById[Lands.at(state.at.x, state.at.z)] or Lands.ById.toon
	local dx, dz = state.at.x - land.x, state.at.z - land.z
	if math.abs(dx) > math.abs(dz) then
		return { id = "over", x = land.x + Lands.HALF / 3 * (if dx < 0 then -1 else 1), z = land.z }
	end
	return { id = "over", x = land.x, z = land.z + Lands.HALF / 3 * (if dz < 0 then -1 else 1) }
end

local KNOTS = 2 -- so few, and what lies under the blanket is nearer than the next land

function Pull.marks(state: any): any
	local marks, at = {}, state.at
	if state.cap and state.seen.friend then
		marks.today = { icon = "moon", x = state.cap.x, z = state.cap.z }
	end
	if not state.seen.eye then
		return marks -- in her first evening the world is large enough without next week
	end
	local least = KNOTS + 1
	for _, one in state.blankets or {} do
		if one.knots < least then
			marks.week, least = { icon = "gift", x = one.x, z = one.z }, one.knots
		end
	end
	for _, id in if marks.week then {} else Lands.NEXT do
		if not Lands.open(id) then
			local land = Lands.ById[id]
			local half = Lands.SIDE / 2
			marks.week = {
				icon = "lock",
				x = math.clamp(at.x, land.x - half, land.x + half),
				z = math.clamp(at.z, land.z - half, land.z + half),
			}
			break
		end
	end
	return marks
end

function Pull.sight(state: any, reach: number): { any }
	local list = {}
	local function add(id: string, at: any)
		local far = at and math.sqrt((at.x - state.at.x) ^ 2 + (at.z - state.at.z) ^ 2)
		if far and far <= reach then
			table.insert(list, { id = id, x = at.x, z = at.z, far = far })
		end
	end
	for id, row in state.open or {} do
		if free(state, id, row) then
			add(id, row)
		end
	end
	if not state.seen.friend then
		add("bridge", Config.BRIDGE)
	elseif not state.seen.touch then
		add("bank", Config.BANK)
	end
	add("hill", state.hill)
	add("cap", state.cap)
	add("home", state.site)
	if state.step < 5 then
		add("pants", Config.WASHING)
	elseif state.step == 5 then
		add("stolen", Config.TOON.STOLEN)
	end
	if state.hearts >= Config.PRINT and not state.print then
		add("print", Config.LAKE)
	end
	table.sort(list, function(a, b)
		return a.far < b.far
	end)
	return list
end

return Pull
