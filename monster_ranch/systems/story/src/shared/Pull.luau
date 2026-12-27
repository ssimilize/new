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
		              lamps = { lit = lights of her home, giant = 0..3 }, wild = { { line, stuff, x, z, size, way } } near by, book = profile.Friends.book,
		              waits = something waits at her ranch and she has not been there since? (the name of a guest: nothing but he),
		              came = { land id }? (new this morning),
		              company = { [who] = true }: guests and new families it has flown to today, got = hearts she has got today
		              (NUMBERS.md 22, SIM.md: one of them a day, the next one after a heart; in a land with all ten hearts as many as there are),
		              heard = global.Hills.waits: the keys of those who have been called and wait for their turn, up = the key of the one who is up,
		              cord = { x, z }? of a land whose ten hearts she has (or all who are here together), which she has not pulled today and has not been shown today,
		              shows = Pull.shows(..),
		              house = the step her home is at, grows = the next one, if she could take it now (shared/Grows), sign = { x, z }? where its
		              sign stands (Home:Sign),
		              door = { x, z, key }?, egged = Pull.door(..), under = session.Hills.hollow, gapes = Pull.gapes(global.Hills.hollow, now),
		              quiet = seconds since something was new to her (Pull.known), first = { { id, x, z } }? rows of content/Firsts that
		              she could do now and never has (session.Story.first; away = true: in another land), with what a tailor has sewn for
		              her (shared/Sews), fetched = { [id] = true }: that she has taken, owned = profile.HeroStudio.owned, sun = Firsts.sun(now) }
		    id = the step of the first evening it belongs to, or: hill, cloud, wants, cap, new, home, stones, cord, came, lamp, pants, stolen,
		    champion, print, show, page, task, hollow, grow, over; whom = the guest or family, for state.company; task = the place of `tasks` it is, if it is one
		Pull.still(state, goal) -> "on" | "done" | "gone", x?, z?      a goal that where() gave earlier: is it still one, and where is it now?
		    done = she has done it; gone = it is not there any more, and it was not she. Besides the above: errand = { x, z }? what she wants to
		    have for her ranch and went off for herself (Home:Errand), pulled = profile.Hills.pulls
		Pull.urgent(goal, next) -> boolean      may this one take her away from that one: a Hill that is awake, her own errand, a body for a while
		Pull.key(goal) -> string | nil          under this name it counts in state.shown
		Pull.icon(goal) -> string | nil      the picture of what waits there, for the pointer at the edge of the screen; nil = the light
		Pull.shows(wonder, seen, dusk, met) -> { { id, x, z } }
		    global.Hills.wonder, profile.Hills.wonders, global.Dusk.now, profile.Dusk.met: what happens just now and she has never seen

		Pull.door(hollow, eggs, now) -> { x, z, key } | nil, found
		    global.Hills.hollow, profile.Hills.egg: the way under a Hill that sleeps again, as long as it stays open for a while and she has not
		    found today's lost egg down there. Whoever has never been under one has a house that cannot grow

		Pull.marks({ seen, at, cap, blankets }) -> { today = { icon, x, z }?, week = { icon, x, z }? }
		    the two marks that stand on the screen (NUMBERS.md 21.5; the third, for now, is the light itself): the cap over the land,
		    and the blanket with the fewest knots or the hem of the land that unfolds next
		Pull.new(state) -> { id = "new", x, z, what } | nil      the nearest she has never done: a kind of play that is awake, a family that
		    is not in her book, a row of `first`; with nothing of that around her what lies in another land: the ranch of somebody else, a
		    lawn, the Hill that wakes next, a family. what = "race", "wild budling", "stalk", "hill g_plush_1": counts by itself in `shown`
		Pull.known(state) -> n      how many things she knows. It has changed: something was new
		Pull.lamp(state) -> row of state.wild | nil      whose family would light one of the last dark lamps
		Pull.borrowed(loans, free, size, now) -> 2 | 3 | nil, seconds it is left (state.body, state.left)      loans = session.Big.loans: the body that makes possible, if it is a large one
		Pull.blows({ { line, holds } }) -> boolean      one of these friends can make a wind as large as a house (state.wind)
		Pull.wants(task) -> size | nil        exactly this body solves it: a house for the footbridge, a hill for the view (systems/tasks)

		Pull.waits({ eggs, morning, guests, sack }, now) -> { [name] = true }
		    what waits at her ranch: a ripe egg, finished work, a guest with a present, somebody in a sack

		Pull.verb(topic, what) -> string | nil      what her hands did, in one word, when this was told on the bus: a kind of task says it
		    itself (KINDS verb: fit, steer, look, carry ..); fight, build, hill, leap, cloud and show are words of their own
		Pull.after(hands, verb) -> hands            and now this
		Pull.tired(hands) -> verb | nil             done twice in a row: a third one only if nothing else stands within Config.LEAD.tired

		Pull.sight(state, reach) -> { { id, x, z, far } }
		    everything that pulls within so many studs, nearest first. After any end it should be three (scripts/evening counts)

	As long as the beginning lasts (shared/First) it is the next step of that and nothing else; pour = a friend asks for her light just now.
	After it, what is happening now comes first (an old one is awake; she is a hill herself and could play with a cloud; borrowed lights burn, and the nearest thing that needs just that body stands there), then the cap over the land,
	then, when nothing has been new for a minute, what she has never done, then the first evening in its order, then what waits at home, the three stones when the land is happy enough, its cord, the land
	with a new family, somebody whose family would light one of the last dark lamps on the giant's collar, then what the Baron did, a champion who takes her seriously by now, the footprint, and what is open near by: first
	what still has a heart of the land in it, for somebody who follows the light from thing to thing calls a Hill on her second evening;
	without one a giant at dusk or a wonder that she has never seen, somebody she knows in a stuff her book does not have (never after a fight), and then
	whatever is awake. It never asks for silver.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Hearts = require(ReplicatedStorage.Content.Hearts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local HillConfig = require(ReplicatedStorage.Systems.Hills.Config) :: any
local FriendsConfig = require(ReplicatedStorage.Systems.Friends.Config) :: any
local Config = require(script.Parent.Config)
local First = require(script.Parent.First)
local Rules = require(script.Parent.Rules)

local Pull = {}

local AWAKE = 1500 -- an old one further away than that is not for now
local SEE = 900 -- and of tasks only what lies in this land or the next
local PACE = 36 -- studs a second as a house, the slower of the two large ones

local SLEEPS = Firsts.kinds()

-- Whoever calls her while she is on her way to something else.
local RANK: { [string]: number } = { hill = 4, errand = 3, cloud = 2, wants = 1 }

-- What lies on a Hill asleep (the nose one tickles) is not there while he is up. [task] = his key
local LIES: { [string]: string } = {}
for _, places in (require(ReplicatedStorage.Systems.Tasks.Config) :: any).PLACES do
	for _, place in places do
		if place.hill then
			LIES[place.id] = place.hill
		end
	end
end
-- Nor one of a Hill whose door stands open: his nose turns away from every feather (tasks, Sneeze).
local function away(state: any, id: string): boolean
	local hill = LIES[id]
	return hill ~= nil and (hill == state.up or hill == state.gapes)
end

-- Would she get something for it now: not solved, not paid today, awake for her, there at all, and no footprint of hers still filling.
local function free(state: any, id: string, row: any): boolean
	if away(state, id) then
		return false
	end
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

-- All ten hearts: what is left of its patch makes the land no happier.
local function happy(state: any, land: string?): boolean
	return land ~= nil and Hearts.count(bits(state, land)) >= Hearts.ENOUGH
end

-- Is there still a piece of the patch in it, for her?
local function gives(state: any, id: string, row: any): boolean
	local kind = (require(ReplicatedStorage.Systems.Tasks.Config) :: any).KINDS[row.kind]
	local sew = kind and kind.sew
	if not sew or not state.sewn then
		return false
	end
	local land = Lands.at(row.x, row.z)
	if happy(state, land) then
		return false
	elseif sew == "game" and not (OWNS[land] or {})[row.kind] then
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
-- So one a day, and the next one after a heart; where the land has all its hearts there is nothing it could keep her from.
local function welcome(state: any, who: string): boolean
	if happy(state, Lands.at(state.at.x, state.at.z)) then
		return true
	end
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
	for _, print in state.ponds or {} do
		if (print.full or 0) < 10 then
			kinds.pond = true -- she has stamped one, and it fills while she does something else
		end
	end
	return kinds
end

-- She can go up to it and it plays with her: not a Hill, nobody else's, and it does not belong to a chord or an errand (`way`: that has an end of its own).
local function meets(row: any): boolean
	return row.size <= 2 and not row.only and not row.way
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
	for _, list in { done(state), state.book or {}, state.seen or {}, state.owned or {} } do
		for _ in list do
			n += 1
		end
	end
	for _, bits_ in state.sewn or {} do
		n += 100 * bits_ -- every piece is another bit: a changed number is something new
	end
	return n
end

-- A face she knows in a stuff she has never met it in: that page of her book is still empty. There is nearly always one, for a year; so it comes last,
-- and never when her hands have just had a match.
local function page(state: any): any
	if state.hands and state.hands[1] == "fight" then
		return nil
	end
	local has, best, least = families(state), nil, SEE * SEE
	for _, row in state.wild or {} do
		local id = row.stuff and row.line .. "_" .. row.stuff
		local far = (row.x - state.at.x) ^ 2 + (row.z - state.at.z) ^ 2
		if
			id
			and has[row.line]
			and not (state.book or {})[id]
			and meets(row)
			and far < least
			and fresh(state, "page " .. id)
		then
			best, least = row, far
		end
	end
	return best
end

function Pull.new(state: any): any
	local best, least = nil, SEE
	local function look(what: string, at: any, reach: number, task: string?)
		local far = math.sqrt((at.x - state.at.x) ^ 2 + (at.z - state.at.z) ^ 2)
		if far < math.min(least, reach) and fresh(state, "new " .. what) then
			best, least = { id = "new", what = what, x = at.x, z = at.z, task = task }, far
		end
	end
	local kinds, has = done(state), families(state)
	for id, row in state.open or {} do
		if not kinds[row.kind] and free(state, id, row) then
			look(row.kind, row, SEE, id)
		end
	end
	for _, row in state.first or {} do
		if not kinds[row.id] and not row.away then
			look(row.id, row, SEE)
		end
	end
	-- Nothing new is awake: then to somebody who sleeps, whom she can stamp awake. That uses up the next sunrise, so only one ahead.
	if not best and state.sun and state.caps and (state.caps.sun or 0) <= state.sun then
		for id, row in state.open or {} do
			if SLEEPS[row.kind] and not kinds[row.kind] and not row.till then
				look(row.kind, row, SEE, id)
			end
		end
	end
	-- A family that does not live with her yet is only perhaps a new face: when there is nothing else, and once.
	for _, row in if best then {} else state.wild or {} do
		local what = "wild " .. row.line
		if
			not has[row.line]
			and meets(row)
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
			local line, empty = string.match(row.id, "^wild (.+)$"), string.match(row.id, "^page (.+)$")
			if
				row.away
				and not kinds[row.id]
				and not (line and (has[line] or not welcome(state, row.id)))
				and not (
					empty
					and ((state.book or {})[empty] or not happy(state, Lands.at(state.at.x, state.at.z)))
				)
			then
				look(row.id, row, math.huge)
			end
		end
		if best then
			best.beyond = true
		end
	end
	if best and string.sub(best.what, 1, 5) == "wild " then
		best.whom, best.line = best.what, string.sub(best.what, 6)
	elseif best and string.sub(best.what, 1, 5) == "page " then
		best.line, best.stuff = string.match(best.what, "^page (.+)_([^_]+)$")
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
local function task(state: any, hole: boolean?, body: number?, reach: number?): (any, boolean?)
	local best, least = nil, reach or SEE
	local other, near = nil, Config.LEAD.tired -- the nearest that asks something else of her hands
	local tired = Pull.tired(state.hands)
	local heart, close = nil, SEE
	for id, row in state.open or {} do
		local mouse = row.kind == "hole"
		if
			free(state, id, row)
			and (body ~= nil or Pull.wants(id) ~= 3 or state.seen.giant) -- a body she has never had: she finds that by herself
			and fresh(state, "task " .. id)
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

-- One rope after the other, the nearest first: each of them is something she has done, and the fourth lets the cloth down. The one that
-- wants a wind as large as a house comes last, and only when one of her friends can do that.
local function rope(state: any): (any, string?)
	local best, name, least = nil, nil, math.huge
	for id, place in Config.TOON.PLACES do
		local far = math.sqrt((place.x - state.at.x) ^ 2 + (place.z - state.at.z) ^ 2)
		if place.size > 1 then
			far = if state.wind then far + 1e5 else math.huge
		end
		if not (state.did or {})[id] and far < least then
			best, name, least = place, id, far
		end
	end
	return best, name
end

-- -> where, id of the goal, and what still() needs: the rope, or whether the lights are out of the cloth and want to go into the mill
local function deed(state: any): (any, string, any?)
	if state.step < 5 then
		if not fresh(state, "pants") then
			return nil, ""
		elseif state.step == 4 then
			return if state.pants == 0 then Config.MILL else Config.WASHING,
				"pants",
				{ down = state.pants == 0 }
		elseif state.hearts < Config.TOON.HEARTS then
			return nil, "pants"
		end
		local at, name = rope(state)
		return at, "pants", { rope = name, size = at and at.size }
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
			if state.up == row.key or table.find(state.heard or {}, row.key) then
				return nil -- somebody has called him, he only waits for his turn
			end
			local x, z = Event.world(row, C.STONES[2][1], C.STONES[2][2])
			return { x = x, z = z, key = row.key }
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
		if line and not has[row.line] and Lands.open(line.world) and meets(row) and far < least then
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

-- For the first two of her own: the nearest one that comes along after one fight, and whom she has not got yet. A rare one is as good as far away.
local FAR = 400
local function easy(state: any): any
	local has, best, least = families(state), nil, math.huge
	for _, row in state.wild or {} do
		local line = Lines.ById[row.line]
		if line and not has[row.line] and meets(row) then
			local far = math.sqrt((row.x - state.at.x) ^ 2 + (row.z - state.at.z) ^ 2)
				+ (FriendsConfig.HEARTS[line.rarity] - 1) * FAR
			if far < least then
				best, least = row, far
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
	hideout = function(state)
		return state.site
	end,
	place = function(state)
		return state.site
	end,
	team = easy,
	work = function(state)
		return state.site
	end,
	eye = function(state) -- not a minute before he opens it: nobody is sent home for nothing
		return if Rules.eye(state.seen, state.minutes or 0) then state.site else nil
	end,
	giant = function(state)
		return (deed(state))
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

function Pull.borrowed(loans: any, spare: number, size: number, now: number): (number?, number?)
	local soon = nil
	for _, loan in loans or {} do
		if (loan.n or 0) > 0 and (not loan.back or loan.back > now) then
			soon = math.min(soon or math.huge, (loan.back or math.huge) - now)
		end
	end
	local body = math.max(size, Big.sizeOf(Big.cost(size) + math.max(spare, 0)))
	if soon and body >= 2 then
		return body, soon
	end
	return nil
end

function Pull.blows(friends: { any }): boolean
	for _, one in friends do
		local line = Lines.ById[one.line]
		if line and Config.TOON.WIND[line.trick] and one.holds >= 2 then
			return true
		end
	end
	return false
end

function Pull.door(hollow: any, eggs: any, now: number): (any, boolean)
	local row = hollow and HillConfig.ByKey[hollow.key]
	local today = Calendar.day(now)
	for _, day in eggs or {} do
		if day == today then
			return nil, true
		end
	end
	if not row or not row.door or hollow.till - now < Config.LEAD.door then
		return nil, false
	end
	return { x = row.door[1], z = row.door[2], key = hollow.key }, false
end

-- The Hill whose door is open now, also for whoever has been down there already.
function Pull.gapes(hollow: any, now: number): string?
	return hollow and now < hollow.till and hollow.key or nil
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

function Pull.key(goal: any): string?
	return if goal.what
		then goal.id .. " " .. goal.what
		elseif goal.task and not Config.ById[goal.id] then "task " .. goal.task
		elseif goal.id == "page" then "page " .. goal.line .. "_" .. goal.stuff
		elseif goal.id == "over" then nil
		elseif Config.ById[goal.id] or RANK[goal.id] then nil
		else goal.id
end

-- Only what one word would say, too. For all else it is the light she follows.
local ICONS: { [string]: string } = {
	bridge = "fight",
	friend = "fight",
	champion = "crown",
	team = "paw",
	lamp = "flame",
	page = "paw",
	hill = "flag",
	stones = "hammer",
	cord = "hand",
	cap = "hanger",
	hollow = "secret",
	grow = "home",
	pants = "hanger", -- the giant washing on its line
	came = "friends",
	errand = "gift",
	stolen = "bag",
	hideout = "home",
	place = "home",
	work = "home",
	home = "home",
	eye = "home",
	cloud = "cloud",
	show = "secret",
	["new rival"] = "fight",
	["new visit"] = "home",
	["new cloud"] = "cloud",
	["new law"] = "cloud",
	["new wonder"] = "secret",
	["new coat"] = "hanger", -- the picture at the tailor's own door
	["new coat shop"] = "hanger",
}
Pull.ICONS = ICONS
function Pull.icon(goal: any): string?
	local what = goal.what
	return if what and (string.sub(what, 1, 5) == "wild " or string.sub(what, 1, 5) == "page ")
		then "paw"
		elseif goal.id == "home" and string.sub(goal.whom or "", 1, 5) == "gift " then "gift"
		else ICONS[if what then goal.id .. " " .. what else goal.id]
end

function Pull.urgent(goal: any, next: any): boolean
	return next ~= nil and (RANK[next.id] or 0) > (RANK[goal.id] or 0)
end

-- The nearest of this family to where it was; it walks about.
local STROLLS = 160
local function same(state: any, line: string, goal: any): any
	local best, least = nil, STROLLS * STROLLS
	for _, row in state.wild or {} do
		local far = (row.x - goal.x) ^ 2 + (row.z - goal.z) ^ 2
		local right = row.line == line and (not goal.stuff or row.stuff == goal.stuff)
		if right and meets(row) and far < least then
			best, least = row, far
		end
	end
	return best
end

-- What becomes of each kind of goal: true = done; nil and a place = still on; nil and nil = gone.
local STILL: { [string]: (any, any) -> (boolean?, any) } = {
	hill = function(state)
		return nil, state.hill
	end,
	errand = function(state)
		return state.errand == nil, state.errand
	end,
	cloud = function(state)
		return nil, state.cloud
	end,
	cap = function(state, goal)
		local caps = state.caps or {}
		if (caps.been or {})[goal.cap] or (caps.woken or {})[goal.cap] then
			return true
		end
		return nil, state.cap and state.cap.id == goal.cap and state.cap or nil
	end,
	home = function(state)
		return nil, state.waits and state.site or nil
	end,
	stones = function(state, goal)
		return (state.friends or {})[goal.land] == true
			or state.up == goal.key -- she sees the ground rise
			or table.find(state.heard or {}, goal.key) ~= nil,
			goal
	end,
	hollow = function(state, goal)
		return state.under ~= nil and state.under ~= false or state.egged == true,
			state.door and state.door.key == goal.key and state.door or nil
	end,
	grow = function(state, goal) -- to be at home is not enough: he waits at his sign
		return (state.house or 0) >= goal.step, state.grows and (state.sign or state.site) or nil
	end,
	cord = function(state, goal)
		return (state.pulled or {})[goal.land] == state.day, goal
	end,
	came = function(state, goal)
		return Lands.at(state.at.x, state.at.z) == goal.land, goal
	end,
	champion = function(state, goal)
		return Hearts.has(bits(state, goal.land), "champion" .. goal.n), goal
	end,
	print = function(state, goal)
		return state.print == true, goal
	end,
	show = function(state, goal)
		for _, one in state.shows or {} do
			if one.id == goal.show then
				return nil, goal
			end
		end
		-- Over, or she has seen it: then she was there.
		return if (goal.x - state.at.x) ^ 2 + (goal.z - state.at.z) ^ 2 < 200 ^ 2 then true else nil, nil
	end,
}
for _, id in { "pants", "stolen", "giant" } do
	STILL[id] = function(state, goal)
		return state.step ~= goal.step
			or goal.rope ~= nil and (state.did or {})[goal.rope] == true
			or goal.down == false and state.pants == 0,
			goal
	end
end
for _, id in { "hideout", "place", "work", "eye" } do
	STILL[id] = function(state) -- he may have carried it somewhere else
		return nil, state.site
	end
end

function Pull.still(state: any, goal: any): (string, number?, number?)
	local done_, at: any = nil, goal
	local line = goal.line
	if goal.id ~= "hill" and Config.ById[goal.id] and state.seen[goal.id] then -- "hill" as a goal is one that is awake now
		return "done"
	elseif goal.task then
		local row = (state.open or {})[goal.task]
		local print = (state.ponds or {})[goal.task]
		if (state.paid or {})[goal.task] == (state.day or -1) or print and (print.full or 0) < 10 then
			return "done"
		end
		local there = row and not row.till and not away(state, goal.task)
		at = if there and (goal.id ~= "wants" or state.body) then row else nil
	elseif line then
		at = same(state, line, goal)
		if if goal.stuff then (state.book or {})[line .. "_" .. goal.stuff] else families(state)[line] then
			return "done"
		elseif
			not at
			and (goal.x - state.at.x) ^ 2 + (goal.z - state.at.z) ^ 2 > (Config.LEAD.wild - STROLLS) ^ 2
		then
			at = goal -- too far away to know
		end
	elseif goal.what then
		local caps = state.caps or {}
		if done(state)[goal.what] or (caps.been or {})[goal.what] or (state.fetched or {})[goal.what] then
			return "done"
		end
		local ends = string.sub(goal.what, 1, 5) == "hill " or string.sub(goal.what, 1, 4) == "coat"
		for _, row in state.first or {} do
			if row.id == goal.what then
				at, ends = row, false
			end
		end
		if ends then
			at = nil -- it has slept its last, or somebody was there before; she has spent what the tailor wants
		end
	elseif STILL[goal.id] then
		done_, at = STILL[goal.id](state, goal)
	end
	if done_ then
		return "done"
	elseif not at then
		return "gone"
	end
	return "on", at.x, at.z
end

function Pull.where(state: any): any
	-- more = what still() needs to know about it later
	local function to(id: string, at: any, more: any?): any
		if not at then
			return nil
		end
		local goal = more or {}
		goal.id, goal.x, goal.z = id, at.x, at.z
		for task_, row in state.open or {} do
			if row == at then
				goal.task = task_
			end
		end
		return goal
	end
	-- The beginning: one thing after the other, and nothing else calls.
	if First.on(state.seen) then
		if state.pour then
			return nil -- a friend asks for her light just now
		end
		for _, id in First.STEPS do
			if id == "horse" and not state.seen.horse then
				-- The hand shows it. Whoever walks off as a kitten instead must not be without an aim: the one on the bridge waits for a kitten, too.
				local dx, dz = state.at.x - Config.SNEEZE.x, state.at.z - Config.SNEEZE.z
				return if dx * dx + dz * dz > Config.LEAD.strays ^ 2 then to("bridge", Config.BRIDGE) else nil
			elseif not state.seen[id] then
				local at = WAYS[id](state)
				return to(id, at, { step = state.step, line = if id == "team" and at then at.line else nil })
			end
		end
	end
	-- Nobody is called to a Hill before she has a home: it takes more light than she has, and she has just learned to follow.
	if state.hill and (state.seen.place or state.seen.hill) then
		local far = math.sqrt((state.hill.x - state.at.x) ^ 2 + (state.hill.z - state.at.z) ^ 2)
		if far < AWAKE then
			return to("hill", state.hill)
		end
	end
	if state.errand then
		return to("errand", state.errand)
	end
	if state.cloud then
		return { id = "cloud", x = state.cloud.x, z = state.cloud.z, y = state.cloud.y }
	end
	if state.body and state.seen.touch then
		-- Not further than she comes before the lights fly home.
		local thing =
			task(state, nil, state.body, state.left and math.clamp((state.left - 15) * PACE, 0, SEE))
		if thing then
			return to("wants", thing)
		end
	end
	-- He sleeps again, and in his side a door is open for some minutes.
	local door = state.door
	if door and (state.seen.hill or state.seen.place) and fresh(state, "hollow") then
		if (door.x - state.at.x) ^ 2 + (door.z - state.at.z) ^ 2 < SEE * SEE then
			return to("hollow", door, { key = door.key, most = 1 })
		end
	end
	-- Two lights more and a larger ranch, and it lies in her bag: nothing else makes so much of her.
	if state.grows and state.site and state.seen.eye and fresh(state, "grow") then
		return to("grow", state.sign or state.site, { step = state.grows })
	end
	if state.cap then
		return to("cap", state.cap, { cap = state.cap.id })
	end
	if state.seen.place and (state.quiet or 0) >= Config.LEAD.dull then
		local one = Pull.new(state)
		if one and not one.beyond then
			return one
		end
		-- An empty page of her book right here is nearer than what lies over the hills. As long as a heart is left here, that comes first.
		local _, heart = task(state)
		local at = not heart and page(state)
		if at then
			return { id = "page", x = at.x, z = at.z, line = at.line, stuff = at.stuff }
		elseif one then
			return one
		end
	end
	for _, id in Rules.wishes(state.seen, #Config.STEPS) do
		local way = WAYS[id]
		local found = to(id, way and way(state), { step = state.step })
		if found then
			return found
		elseif id == "mama" then
			return nil -- she is in a film
		end
	end
	local guest = if type(state.waits) == "string" then state.waits else nil
	if state.waits and state.site and (not guest or welcome(state, guest)) then
		return { id = "home", x = state.site.x, z = state.site.z, whom = guest }
	end
	local here = Lands.at(state.at.x, state.at.z)
	local call = fresh(state, "stones") and here and stones(state, here)
	if call then
		return to("stones", call, { land = here, key = call.key })
	end
	if state.cord then
		return to("cord", state.cord, { land = Lands.at(state.cord.x, state.cord.z) })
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
		return { id = "came", x = new.x, z = new.z, whom = "came " .. new.id, land = new.id }
	end
	local dark = fresh(state, "lamp") and Pull.lamp(state)
	if dark and welcome(state, "wild " .. dark.line) then
		return { id = "lamp", x = dark.x, z = dark.z, whom = "wild " .. dark.line, line = dark.line }
	end
	-- What the story of Toon wants next. From another land only when nothing is left where she is: she has come here to play here.
	local at, why, more = deed(state)
	local later: any = nil
	if at then
		more = more or {}
		more.step = state.step
		if Lands.at(at.x, at.z) == here then
			return to(why, at, more)
		end
		later = { why, at, more }
	end
	at = fresh(state, "champion") and here and champion(state, here)
	if at then
		local who = (require(ReplicatedStorage.Systems.Folk.Cast) :: any).Champions[at.id]
		return to("champion", at, { land = here, n = who.n })
	elseif state.hearts >= Config.PRINT and not state.print and fresh(state, "print") then
		return to("print", Config.LAKE)
	end
	local open, heart = task(state)
	at = not heart and show(state)
	if at then
		return to("show", at, { show = at.id })
	end
	at = not heart and page(state)
	if at then
		return { id = "page", x = at.x, z = at.z, line = at.line, stuff = at.stuff }
	elseif open then
		return to("task", open)
	end
	-- Nothing is left here: over the border, to the story, else to the nearest thing that waits there.
	if later then
		return to(later[1], later[2], later[3])
	end
	open = task(state, nil, nil, math.huge)
	if open then
		return to("over", open)
	end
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
