--[[
	Pull: where the next thing worth seeing is, for somebody who stands about (it is never said, only looked at: client/Spark).

		Pull.where(state) -> { id, x, z } | nil
		    state = { seen, hearts, at = { x, z }, open = global.Tasks.open, paid = profile.Tasks.done, day, site = { x, z }?,
		              hill = { x, z }?, step = how far the story of Toon is, print = found,
		              cloud = { x, z, y }? the nearest, while she is as big as a hill,
		              cap = { id, x, z }? that hangs for her today, caps = profile.Caps: who of the tasks is still asleep for her,
		              body = 2 | 3? what she can be for a while with lights that are not hers: a house, a hill,
		              hands = { what her hands did last, before that } (Pull.after),
		              waits = something waits at her ranch and she has not been there since?, came = { land id }? (new this morning) }
		    id = the step of the first evening it belongs to, or: hill, cloud, wants, cap, home, came, pants, stolen, print, task, over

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
	then the first evening in its order, then what waits at home, the land
	with a new family, then what the Baron did, the footprint, and whatever is open near by.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(script.Parent.Config)
local Rules = require(script.Parent.Rules)

local Pull = {}

local AWAKE = 1500 -- an old one further away than that is not for now
local SEE = 900 -- and of tasks only what lies in this land or the next

local SLEEPS = Firsts.kinds()

-- Would she get something for it now: not solved, not paid today, and awake for her.
local function free(state: any, id: string, row: any): boolean
	local caps = state.caps
	local asleep = caps
		and SLEEPS[row.kind]
		and not (caps.been or {})[row.kind]
		and not (caps.woken or {})[row.kind]
	return not row.till and not asleep and (state.paid or {})[id] ~= (state.day or -1)
end

local OWN = {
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

-- The nearest open task; hole = only mouse holes (true) or only the others (false); body = only what wants exactly this one.
local function task(state: any, hole: boolean?, body: number?): any
	local best, least = nil, SEE
	local other, near = nil, Config.LEAD.tired -- the nearest that asks something else of her hands
	local tired = Pull.tired(state.hands)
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
			if tired and far < near and verbOf(row.kind) ~= tired then
				other, near = row, far
			end
		end
	end
	return other or best
end

local function deed(state: any): any
	if state.step < 5 then
		return if state.step == 4 or state.hearts >= Config.TOON.HEARTS then Config.WASHING else nil, "pants"
	elseif state.step == 5 then
		return Config.TOON.STOLEN, "stolen"
	end
	return nil, ""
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
	for _, id in Rules.wishes(state.seen, #Config.STEPS) do
		local way = WAYS[id]
		local found = to(id, way and way(state))
		if found then
			return found
		elseif id == "mama" or id == "horse" then
			return nil -- she is in a film, or the hand shows it
		end
	end
	if state.waits and state.site then
		return to("home", state.site)
	end
	local new, least = nil, math.huge
	for _, id in state.came or {} do
		local land = Lands.ById[id]
		local far = math.sqrt((land.x - state.at.x) ^ 2 + (land.z - state.at.z) ^ 2)
		if far < least and Lands.at(state.at.x, state.at.z) ~= id then
			new, least = land, far
		end
	end
	if new then
		return to("came", new)
	end
	local at, why = deed(state)
	if at then
		return to(why, at)
	elseif state.hearts >= Config.PRINT and not state.print then
		return to("print", Config.LAKE)
	end
	at = task(state)
	if at then
		return to("task", at)
	end
	-- Nothing is left here: over the nearest border.
	local land = Lands.ById[Lands.at(state.at.x, state.at.z)] or Lands.ById.toon
	local dx, dz = state.at.x - land.x, state.at.z - land.z
	if math.abs(dx) > math.abs(dz) then
		return { id = "over", x = land.x + Lands.HALF / 3 * (if dx < 0 then -1 else 1), z = land.z }
	end
	return { id = "over", x = land.x, z = land.z + Lands.HALF / 3 * (if dz < 0 then -1 else 1) }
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
