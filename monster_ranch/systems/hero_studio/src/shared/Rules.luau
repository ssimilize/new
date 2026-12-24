--!strict
--[[
	Rules: what a save of the studio means. Pure, for both sides.

		save = { looks = { code or false }, on = n, owned = { [path] = true }, first = boolean, wish = path or false,
		         bag = { path }, throws = n, got = n, day = n, left = n, since = unix, hands = { tailor, shop = { at, left } } }

		Rules.owns(save, path)            Rules.found(save) -> how many pieces, of how many
		Rules.price(path) -> hearts?      Rules.set(save, set) -> found, all
		Rules.can(save) -> owns(path)     for Look.clean and Look.dice
		Rules.look(save) -> look          what she wears now; always a whole one
		Rules.near(save, path, hearts, highest, day) not hers, but nearly: affordable soon, or in a sky she flies through
		Rules.wish(save, hearts, day) -> share, what, n?      how near the wish is, 0..1; what = "hearts" "sky" "throws"
		                                  "tomorrow" "set" "book", n = how much is still missing

	The open world (content/Wardrobe; the way of each row):
		Rules.from(save, id) -> path?     what this source gives next: the first of its pieces she lacks
		Rules.offer(save, id, day) -> { path }      what a tailor (the next piece of each of his sets) or the shop shows now
		Rules.hands(save, id, now) -> 0..3          how many the tailors sew for her now, all together, or the shop sells her
		Rules.sewn(save, id, now) -> key of hands   he has sewn one

	Parcels of the old game, never by chance: both sides know before the flight what hangs in the sky, and it is always something new.
		Rules.due(save, day) -> n         how many may still hang in the sky now
		Rules.parcel(save, day, highest) -> path?      what the next flight carries; highest = the highest open world
		Rules.fly(save, day, highest) -> path?         a flight came home: counts it and puts the parcel into the bag
]]

local Content = game:GetService("ReplicatedStorage").Content
local Calendar = require(Content.Calendar)
local Wardrobe = require(Content.Wardrobe)
local Worlds = require(Content.Worlds)
local Config = require(script.Parent.Config)
local Look = require(script.Parent.Look)
local Rows = require(script.Parent.Rows)

type Any = any

local Rules = {}

function Rules.owns(save: Any, path: string): boolean
	local row = Rows.ById[path]
	if not row then
		return false
	end
	local way = row.way
	if way.kind == "start" then
		return true
	end
	if save and save.owned and save.owned[path] then
		return true
	end
	return way.kind == "book" and (Rules.found(save)) >= way.n
end

-- What the book counts: everything one has to find. Not the poses, which it pays itself, and not what everybody has from the
-- start: more of that must not give a pose away.
function Rules.found(save: Any): (number, number)
	local found, all = 0, 0
	local owned = save and save.owned or {}
	for _, row in Rows.List do
		if row.way.kind ~= "book" and row.way.kind ~= "start" then
			all += 1
			if owned[row.path] then
				found += 1
			end
		end
	end
	return found, all
end

function Rules.can(save: Any): (string) -> boolean
	return function(path: string): boolean
		return Rules.owns(save, path)
	end
end

function Rules.price(path: string): number?
	local row = Rows.ById[path]
	return row and row.way.kind == "hearts" and row.way.n or nil
end

function Rules.set(save: Any, set: string): (number, number)
	local found, all = 0, 0
	for _, row in Rows.Set[set] or {} do
		all += 1
		found += if Rules.owns(save, row.path) then 1 else 0
	end
	return found, all
end

function Rules.look(save: Any): Any
	local code = save and save.looks and save.looks[save.on or 1]
	local look = code and Look.read(code)
	return if look then (Look.clean(look, Rules.can(save))) else Look.first(1)
end

-- ─── The open world ──────────────────────────────────────────────────────────────────

function Rules.from(save: Any, id: string): string?
	for _, row in Rows.From[id] or {} do
		if not Rules.owns(save, row.path) then
			return row.path
		end
	end
	return nil
end

-- How many pieces the tailors sew for her now, all of them together, or the shop sells her: one for each day (the shop: week) since she came
-- for the first time or took the last one; what she did not take waits, up to Wardrobe.WAITS (NUMBERS.md 20).
local function count(id: string, now: number): (string, number)
	if id == "shop" then
		return id, Calendar.week(now)
	end
	return "tailor", Calendar.day(now)
end
function Rules.hands(save: Any, id: string, now: number): number
	local key, today = count(id, now)
	local last = save.hands[key]
	local at = if last then last.at else select(2, count(id, if save.since > 0 then save.since else now))
	local waits = (if last then last.left else 1) + math.max(0, today - at)
	return math.clamp(waits, 0, Wardrobe.WAITS)
end
function Rules.sewn(save: Any, id: string, now: number): string
	local key, today = count(id, now)
	save.hands[key] = { at = today, left = math.max(0, Rules.hands(save, id, now) - 1) }
	return key
end

function Rules.offer(save: Any, id: string, day: number): { string }
	local out, list = {}, Rows.From[id] or {}
	local from = Wardrobe.ById[id]
	if from and from.kind == "tailor" then
		local shown = {}
		for _, row in list do
			if not shown[row.set] and not Rules.owns(save, row.path) then
				shown[row.set] = true
				table.insert(out, row.path)
			end
		end
	else
		for i = 1, #list do
			local row = list[(day * Wardrobe.SHELF + i - 1) % #list + 1]
			if #out < Wardrobe.SHELF and not Rules.owns(save, row.path) then
				table.insert(out, row.path)
			end
		end
	end
	return out
end

-- ─── Parcels ─────────────────────────────────────────────────────────────────────────

local function floor(world: string): number
	-- The dreams hang on the floors one has; from the third world on everybody meets them.
	return table.find(Worlds.List, Worlds.ById[world]) or 3
end

function Rules.near(save: Any, path: string, hearts: number, highest: number, day: number): boolean
	local row = Rows.ById[path]
	if Rules.owns(save, path) then
		return false
	end
	local way = row.way
	if way.kind == "hearts" then
		return way.n <= hearts + Config.NEAR
	elseif way.kind == "book" then
		return way.n <= (Rules.found(save)) + 10
	elseif way.kind == "set" then
		local found, all = Rules.set(save, row.set)
		return found * 2 >= all
	elseif way.kind == "shop" or way.kind == "tailor" then
		return table.find(Rules.offer(save, way.from, day), path) ~= nil
	elseif way.from then
		return Rules.from(save, way.from) == path
	end
	return floor(way.world) <= highest
end

function Rules.due(save: Any, day: number): number
	if #save.bag >= Config.BAG then
		return 0
	end
	local first = 0
	for _, throws in Config.FIRST do
		first += if save.throws + 1 >= throws then 1 else 0
	end
	if save.got < #Config.FIRST then
		return math.max(0, first - save.got)
	end
	-- save.left belongs to save.day; every day since then brings some more.
	local days = if save.day == 0 then 0 else math.max(0, day - save.day)
	return math.min(Config.KEEP, save.left + days * Config.DAILY)
end

local function has(save: Any, path: string): boolean
	return Rules.owns(save, path) or table.find(save.bag, path) ~= nil
end

-- The wish first. Then the set that is nearest to being whole; among equals the one that comes first in the book. In the first
-- days the last piece of a set flies only when there is no other.
function Rules.next(save: Any, highest: number): string?
	local wish = save.wish and Rows.ById[save.wish]
	if
		wish
		and wish.way.kind == "parcel"
		and floor(wish.way.world) <= highest
		and not has(save, wish.path)
	then
		return wish.path
	end
	local best, fewest = nil, math.huge
	for _, set in Rows.Sets do
		local missing, begun, first = 0, false, nil
		for _, row in Rows.Set[set.id] do
			if row.way.kind == "parcel" and floor(row.way.world) <= highest then
				if has(save, row.path) then
					begun = true
				else
					missing += 1
					first = first or row.path
				end
			end
		end
		local far = missing + (if begun then 0 else 100)
		if missing == 1 and save.got < Config.WHOLE then
			far += 1000
		end
		if first and far < fewest then
			best, fewest = first, far
		end
	end
	return best
end

function Rules.parcel(save: Any, day: number, highest: number): string?
	return if Rules.due(save, day) > 0 then Rules.next(save, highest) else nil
end

function Rules.wish(save: Any, hearts: number, day: number): (number, string, number?)
	local row = save.wish and Rows.ById[save.wish]
	if not row then
		return 0, "none"
	end
	local way = row.way
	if way.kind == "hearts" then
		return math.min(1, hearts / way.n), "hearts", math.max(0, way.n - hearts)
	elseif way.kind == "set" then
		local found, all = Rules.set(save, row.set)
		return found / all, "set", all - found
	elseif way.kind == "book" then
		local found = Rules.found(save)
		return math.min(1, found / way.n), "book", math.max(0, way.n - found)
	elseif way.from then
		return 0, way.kind
	elseif Rules.due(save, day) > 0 then
		return 0.95, "sky"
	end
	local at = Config.FIRST[save.got + 1]
	if at then
		return math.clamp(save.throws / at, 0, 0.95), "throws", at - save.throws
	end
	return 0.5, "tomorrow"
end

function Rules.fly(save: Any, day: number, highest: number): string?
	local path = Rules.parcel(save, day, highest)
	local due = Rules.due(save, day)
	save.throws += 1
	if save.got >= #Config.FIRST then
		save.left, save.day = due, day
	end
	if path then
		table.insert(save.bag, path)
		save.got += 1
		if save.got > #Config.FIRST then
			save.left -= 1
		elseif save.got == #Config.FIRST then
			save.left, save.day = 0, day -- two more tomorrow
		end
	end
	return path
end

-- What comes by itself when the last piece of a set is there: its aura, entrance, awakening.
function Rules.whole(save: Any, set: string): { string }
	local out = {}
	for _, row in Rows.Set[set] or {} do
		if row.way.kind == "set" then
			if not Rules.owns(save, row.path) then
				table.insert(out, row.path)
			end
		elseif not Rules.owns(save, row.path) then
			return {}
		end
	end
	return out
end

return Rules
