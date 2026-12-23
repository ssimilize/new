--!strict
--[[
	Judge: the server's eye on a flight. The phone reports where its body was and what it caught; the judge walks
	both in order of time, believes a catch only when the body could have been there, and feeds the Tally.

		local judge = Judge.new(plan, Course.climb(plan), worth)
		local at = Judge.feed(judge, packet, seconds since the launch + Config.EARLY)     judged up to here
		Judge.close(judge, t)                                                             the climb ended at second t
		Judge.dive(judge, Course.dive(plan, metres, coat))                                the second leg
		judge.tally                                                                       what it is worth

	A catch needs three ways that a body of 60 studs a second can make: from the last place it reported to the item,
	from its last catch to the item, and from the item to the next place it reports. A place it could not have
	reached is no offence: the judged body follows it as fast as it can.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tricks = require(ReplicatedStorage.Content.Tricks)
local Config = require(script.Parent.Config)
local Course = require(script.Parent.Course)
local Rules = require(script.Parent.Rules)
local Tally = require(script.Parent.Tally)

type Point = { t: number, x: number, y: number, r: number } -- r: how far off the body may be
export type Judge = {
	plan: Rules.Plan,
	tally: Tally.Tally,
	course: Course.Course,
	at: number, -- judged up to this second of the leg
	index: number, -- the next item
	body: Point, -- the last place it reported, as far as it is believed
	catch: Point?, -- its last catch, when that is newer
	shove: { to: number, left: number }?, -- studs a hazard may still throw it
	used: { [number]: number }, -- by crew slot: the last use that was read
	round: boolean, -- a tiny planet lies on the way
	cell: number?, -- item number of the weather cell
	inside: number?, -- in the cell since
	stayed: number,
}

local EPSILON = 1e-6

local Judge = {}

local function begin(judge: Judge, course: Course.Course)
	judge.course = course
	judge.at, judge.index = 0, 1
	judge.body, judge.catch, judge.shove = { t = 0, x = 0, y = 0, r = 0 }, nil, nil
	judge.cell, judge.inside, judge.stayed = nil, nil, 0
	judge.round = false
	for index, item in course.items do
		if item.kind == "cell" then
			judge.cell = index
		elseif Rules.ruleAt(judge.plan, item.place) == "planet" then
			judge.round = item.kind ~= "glow"
		end
	end
end

function Judge.new(plan: Rules.Plan, course: Course.Course, worth: ((number) -> number)?): Judge
	local judge = { plan = plan, tally = Tally.new(plan, worth), used = {} } :: any
	begin(judge, course)
	return judge
end

-- The turn at the top: the next items are those of the way home, and the body is in the middle.
function Judge.dive(judge: Judge, course: Course.Course)
	begin(judge, course)
	judge.used = {}
	judge.tally.windows, judge.tally.lasso, judge.tally.bubbles = {}, 0, {}
end

-- ─── Ways ────────────────────────────────────────────────────────────────────────────

local function apart(judge: Judge, a: Point, x: number, y: number): number
	local dx, dy = math.abs(x - a.x), y - a.y
	if judge.round then
		dx = math.min(dx, math.abs(Config.PLANET - dx))
	end
	return math.sqrt(dx * dx + dy * dy)
end

-- Studs a body can be away from `a` at second `t` (either side of it).
local function span(judge: Judge, a: Point, t: number): number
	local from, to = math.min(a.t, t), math.max(a.t, t)
	local seconds = to - from + Tally.slowed(judge.tally, from, to)
	local shove = judge.shove
	return Config.SPEED * seconds + a.r + (if shove and from <= shove.to then shove.left else 0)
end

-- A Bolt that ended since the last place: the body stands where the line was.
local function land(judge: Judge, t: number)
	for _, window in judge.tally.windows do
		if window.id == "bolt" and window.to > judge.body.t and window.to < t then
			local x, y = Course.lineAt(judge.course, window.to)
			judge.body, judge.catch = { t = window.to, x = x, y = y, r = Config.SLACK }, nil
		end
	end
end

-- Could the body be within `reach` of (x, y) at the item's moment? `after`: the next place it reports.
local function could(judge: Judge, item: any, x: number, reach: number, after: Point): boolean
	local t, y = item.t, item.y
	if Tally.active(judge.tally, "bolt", t) then
		local lx, ly = Course.lineAt(judge.course, t)
		return apart(judge, { t = t, x = lx, y = ly, r = 0 }, x, y) <= reach + Config.SLACK
	end
	local body, catch = judge.body, judge.catch
	return t - body.t <= Config.STALE + EPSILON
		and apart(judge, body, x, y) <= span(judge, body, t) + reach
		and (catch == nil or apart(judge, catch, x, y) <= span(judge, catch, t) + reach)
		and apart(judge, after, x, y) <= span(judge, after, t) + reach
end

-- A place the phone reports.
local function see(judge: Judge, t: number, x: number, y: number)
	land(judge, t)
	local tally = judge.tally
	if Tally.active(tally, "bolt", t) then
		x, y = Course.lineAt(judge.course, t)
	else
		local body, shove = judge.body, judge.shove
		local way = apart(judge, body, x, y)
		local free = span(judge, body, t) + Config.SLACK
		if shove and body.t <= shove.to then
			shove.left -= math.clamp(way - (free - shove.left), 0, shove.left)
		end
		if way > free then
			local dx = x - body.x
			if judge.round then
				dx -= math.floor(dx / Config.PLANET + 0.5) * Config.PLANET
			end
			x, y = body.x + dx * free / way, body.y + (y - body.y) * free / way
		end
	end
	judge.body, judge.catch = { t = t, x = x, y = y, r = Config.SLACK }, nil

	local cell = if judge.cell then judge.course.items[judge.cell] else nil
	if cell and t >= cell.t and t <= cell.t + cell.stay :: number + EPSILON then
		if apart(judge, judge.body, cell.x, cell.y) <= cell.size :: number + Config.SLACK then
			judge.inside = judge.inside or t
			judge.stayed = math.max(judge.stayed, t - judge.inside :: number)
		else
			judge.inside = nil
		end
	end
end

-- ─── Packets ─────────────────────────────────────────────────────────────────────────

local function set(list: { number }?): { [number]: boolean }
	local out = {}
	for _, index in list or {} do
		out[index] = true
	end
	return out
end

-- Does this use put a Bolt on: her own, a copied one, or one that a duet lights again?
local function bolts(judge: Judge, use: any): boolean
	local tally, pet, t = judge.tally, judge.plan.crew[use.slot], use.t / 100
	if not pet or Tally.wait(tally, use.slot, t) > Config.GRACE then
		return false
	end
	local before = tally.use
	return (if pet.trick == "copy" then tally.last else pet.trick) == "bolt"
		or (before ~= nil and before.id == "bolt" and not before.long and t - before.t <= Tricks.DUET)
end

-- Studs by which something between an item and the next reported place may throw the body: a hazard that was hit, or
-- a Bolt (from anywhere).
local function thrown(judge: Judge, hit: { [number]: boolean }, used: { any }, u: number, to: number): number
	while used[u] and used[u].t / 100 <= to do
		if bolts(judge, used[u]) then
			return math.huge
		end
		u += 1
	end
	local items, studs = judge.course.items, 0
	local index = judge.index + 1
	while items[index] and items[index].t <= to do
		if hit[index] and items[index].kind == "hazard" then
			studs = math.max(studs, Config.HAZARDS[items[index].hazard :: string].shove)
		end
		index += 1
	end
	return studs
end

-- Reads one report. `latest`: the newest second of this leg that can be true. Returns the second up to which all is
-- judged; the phone sends everything after it again.
function Judge.feed(judge: Judge, packet: any, latest: number): number
	local tally, items, way = judge.tally, judge.course.items, packet.way
	local count = #way // 3
	if count == 0 then
		return judge.at
	end
	local horizon = math.min(way[3 * count - 2] / 100, latest, judge.course.seconds)
	if horizon <= judge.at then
		return judge.at
	end
	local caught, hit = set(packet.caught), set(packet.hit)
	local used = table.clone(packet.used or {})
	table.sort(used, function(a, b)
		return if a.t ~= b.t then a.t < b.t else a.slot < b.slot
	end)

	local s, u = 1, 1
	while s <= count and way[3 * s - 2] / 100 <= judge.at do
		s += 1
	end
	while true do
		local item = items[judge.index]
		local use = used[u]
		local itemAt = if item and item.t <= horizon then item.t else math.huge
		local useAt = if use and use.t / 100 <= horizon then use.t / 100 else math.huge
		local placeAt = if s <= count then way[3 * s - 2] / 100 else math.huge
		if itemAt == math.huge and useAt == math.huge and placeAt > horizon then
			break
		elseif itemAt <= useAt and itemAt <= placeAt then
			land(judge, itemAt)
			local reach = Tally.reach(tally, item)
			local got = false
			local claimed = if item.kind == "hazard" then hit[judge.index] else caught[judge.index]
			if item.kind ~= "cell" and claimed and reach < math.huge and s <= count then
				local after: Point = {
					t = placeAt,
					x = way[3 * s - 1] / 10,
					y = way[3 * s] / 10,
					r = Config.SLACK + thrown(judge, hit, used, u, placeAt),
				}
				local x = item.x
				got = could(judge, item, x, reach, after)
				if not got and Tally.twin(tally, item) then
					x = -x
					got = could(judge, item, x, reach, after)
				end
				if got then
					judge.catch = { t = itemAt, x = x, y = item.y, r = reach }
				end
			end
			local _, what = Tally.pass(tally, item, got)
			if what == "hit" then
				local shove = Config.HAZARDS[item.hazard :: string].shove
				judge.shove = { to = itemAt + Config.WOBBLE, left = shove }
			end
			judge.index += 1
		elseif useAt <= placeAt then
			-- Read once: the same use comes again when an answer was lost.
			if useAt >= judge.at and useAt > (judge.used[use.slot] or -1) then
				judge.used[use.slot] = useAt
				Tally.trick(tally, use.slot, useAt)
			end
			u += 1
		else
			see(judge, placeAt, way[3 * s - 1] / 10, way[3 * s] / 10)
			s += 1
		end
	end

	local cell = judge.cell
	if cell and caught[cell] and judge.stayed >= Config.CELL_JUDGE - EPSILON then
		Tally.pass(tally, items[cell], true)
	end
	judge.at = horizon
	return horizon
end

-- The leg ended at second `to`: whatever was not reported up to there went by uncaught.
function Judge.close(judge: Judge, to: number)
	local items = judge.course.items
	while items[judge.index] and items[judge.index].t <= to do
		if items[judge.index].kind ~= "cell" then
			Tally.pass(judge.tally, items[judge.index], false)
		end
		judge.index += 1
	end
	judge.at = math.max(judge.at, to)
end

return Judge
