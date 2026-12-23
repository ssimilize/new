--!strict
--[[
	Course: where every star, ring and hazard of a flight hangs. A pure function of the plan, so the server and the
	phone build the same one and never send it.

		local up = Course.climb({ seed = 7, top = 2.4, climb = 16 })      top as z, seconds as whole bars
		local down = Course.dive({ seed = 7 }, 410, "rain")               metres reached, weather over the nest
		up.items[12]            { t, kind, x, y, place, value, line, spare?, size?, stay?, hazard?, gate? }
		up.line                 the ring line, a place for every sixteenth: Course.lineAt(up, t) -> x, y

	How a climb is made: the floors it breaks through lie on beats (Laws.crossings) and cut it into verses. A verse
	opens with a gate (a ring in the hole of the floor, eight stars around it) and the signature of its world, goes on
	with phrases and their answers, and ends in a run-up that brings the line back to the middle, right into the next
	gate or up to the top. Rings and hazards lie on the eighths of the music, stars on the sixteenths.

	Numbers are rounded before anything is compared, and only + - * / and sqrt shape the lines, so the digits are
	the same everywhere.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Laws = require(ReplicatedStorage.Content.Laws)
local SkyRules = require(ReplicatedStorage.Content.SkyRules)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)
local Phrases = require(script.Parent.Phrases)

export type Item = {
	t: number,
	kind: string, -- star, ring, hazard; glow, cell on the dive
	x: number,
	y: number,
	place: number,
	value: number, -- what a star is worth here
	line: boolean, -- it hangs on the ring line: Bolt takes it
	spare: boolean?, -- a star beside others at the same moment: more than one body can catch
	size: number?, -- radius of a hazard or cell
	stay: number?, -- seconds a cell flies along
	hazard: string?, -- its kind
	toss: number?, -- a jelly wall throws to this side (1 right, -1 left), into a line of five stars
	gate: number?, -- a ring in a floor: the place that begins behind it
	born: number,
}
export type Course = { seconds: number, items: { Item }, line: { { number } } }
export type Plan = {
	seed: number,
	top: number,
	climb: number,
	dive: number?,
	rule: string?, -- a sky rule for the whole climb, whatever the place
}

local STEP = Config.STEP
local HALF = STEP / 2 -- a sixteenth: stars and the line
local BAR = 8 -- eighths
local RINGS = 1.2 -- a second, gates included
local curves = Phrases.Curves

local Course = {}

local function hundredths(value: number): number
	return math.floor(value * 100 + 0.5) / 100
end

local function tenths(value: number): number
	return math.floor(value * 10 + 0.5) / 10
end

local function letter(text: string, index: number): string
	return string.sub(text, index, index)
end

local function countOf(text: string, what: string): number
	local count = 0
	for index = 1, #text do
		if letter(text, index) == what then
			count += 1
		end
	end
	return count
end

-- ─── Items ───────────────────────────────────────────────────────────────────────────

-- Eight stars on the hoop of a ring, six in a bunch: places around the middle.
local JEWEL = {
	{ 2.5, 0 },
	{ 1.8, 1.8 },
	{ 0, 2.5 },
	{ -1.8, 1.8 },
	{ -2.5, 0 },
	{ -1.8, -1.8 },
	{ 0, -2.5 },
	{ 1.8, -1.8 },
}
local BUNCH = { { 1.7, 0 }, { 0.9, 1.5 }, { -0.9, 1.5 }, { -1.7, 0 }, { -0.9, -1.5 }, { 0.9, -1.5 } }

-- One flight under construction.
type Draft = {
	rng: any,
	items: { Item },
	line: { { number } },
	seconds: number,
	place: (number) -> number,
	shift: (number, number) -> number, -- what a sky rule does to x at a moment
	rings: number,
}

local function add(draft: Draft, kind: string, t: number, x: number, y: number, online: boolean): Item
	t = hundredths(t)
	local place = draft.place(t)
	local item: Item = {
		t = t,
		kind = kind,
		x = tenths(math.clamp(draft.shift(x, t), -Config.ACROSS, Config.ACROSS)),
		y = tenths(math.clamp(y, -Config.UP, Config.UP)),
		place = place,
		value = if kind == "star" then Laws.starValue(place) else 0,
		line = online,
		born = #draft.items + 1,
	}
	table.insert(draft.items, item)
	if kind == "ring" then
		draft.rings += 1
	end
	return item
end

local function finish(draft: Draft): Course
	table.sort(draft.items, function(a, b)
		if a.t ~= b.t then
			return a.t < b.t
		end
		return a.born < b.born
	end)
	return { seconds = draft.seconds, items = draft.items, line = draft.line }
end

local function jewel(draft: Draft, t: number, x: number, y: number)
	for index, offset in JEWEL do
		add(draft, "star", t + (index - 1) / 64, x + offset[1], y + offset[2], true)
	end
end

local function bunch(draft: Draft, t: number, x: number, y: number, online: boolean)
	for index, offset in BUNCH do
		add(draft, "star", t + (index - 1) * STEP / 6, x + offset[1], y + offset[2], online)
	end
end

-- ─── Hazards ─────────────────────────────────────────────────────────────────────────

-- Where a body is that a jelly wall has thrown, studs to the side: there and back, a star for every 0.07 seconds.
local THROWN = { 5.7, 7.9, 10.4, 11, 7.1 }

-- Puts one at (x, y), but never nearer to the line than a careful body needs. No room: none.
local function hazard(
	draft: Draft,
	kind: string,
	free: number,
	t: number,
	x: number,
	y: number,
	px: number,
	py: number
)
	local size = Config.HAZARDS[kind].size
	local need = size + Config.BODY + free
	local dx, dy = x - px, y - py
	local distance = math.sqrt(dx * dx + dy * dy)
	if distance < 0.5 then
		dx, dy, distance = if px > 0 then -1 else 1, 0, 1
	end
	if distance < need then
		x, y = px + dx / distance * need, py + dy / distance * need
	end
	x, y = math.clamp(x, -15.5, 15.5), math.clamp(y, -9.5, 9.5)
	dx, dy = x - px, y - py
	if dx * dx + dy * dy < (need - 0.4) * (need - 0.4) then
		return
	end
	local item = add(draft, "hazard", t, 0, 0, false)
	item.x, item.y = tenths(draft.shift(x, item.t)), tenths(y)
	item.size, item.hazard = size, kind
	if kind == "wall" then
		-- The throw is a present: to the side with more room. No dice: everything behind it stays where it was.
		local toss = if math.abs(x) >= 4
			then (if x > 0 then -1 else 1)
			elseif math.floor(item.t * 4) % 2 == 0 then 1
			else -1
		item.toss = toss
		for index, off in THROWN do
			local at = item.t + 0.05 + 0.07 * index
			if at < draft.seconds - 0.5 then
				add(draft, "star", at, x + toss * off, y + 0.13 * off, false).spare = true
			end
		end
	end
end

local function hazards(
	draft: Draft,
	kind: string,
	free: number,
	what: string,
	t: number,
	p: { number },
	s: { number }?
)
	local px, py = p[1], p[2]
	local need = Config.HAZARDS[kind].size + Config.BODY + free
	if what == "m" then
		hazard(draft, kind, free, t, -px, -py, px, py)
	elseif what == "i" then
		hazard(draft, kind, free, t, 0, 0, px, py)
	elseif what == "n" then
		hazard(draft, kind, free, t, px * 0.9, py * 0.9, px, py)
	elseif what == "g" then
		hazard(draft, kind, free, t, px - need, py, px, py)
		hazard(draft, kind, free, t, px + need, py, px, py)
	elseif what == "c" then
		hazard(draft, kind, free, t, px, py - need, px, py)
		hazard(draft, kind, free, t, px, py + need, px, py)
	elseif what == "s" and s then
		local out = if s[1] > px then 1 else -1
		hazard(draft, kind, free, t, s[1] + out * (Config.HAZARDS[kind].size + 1.6), s[2], px, py)
	elseif what == "f" then
		local x, y = draft.rng:Int(-120, 120) / 10, draft.rng:Int(-60, 60) / 10
		hazard(draft, kind, free, t, x, y, px, py)
	end
end

-- ─── Phrases ─────────────────────────────────────────────────────────────────────────

-- Where the line stands, and which way round the last phrase was flown.
type Hand = { x: number, y: number, mx: number, my: number }

-- What a place asks for.
type Verse = { level: number, world: string, hazard: string, rule: string?, across: number, up: number }

local function verseOf(place: number, whole: string?): Verse
	local level = Phrases.LEVELS[place] or 6
	local world = Worlds.List[Laws.art(place)]
	local ofZone = SkyRules.ofZone(Laws.zone(place))
	local rule = whole or (if ofZone then ofZone.id else nil)
	return {
		level = level,
		world = world.id,
		hazard = if rule == "storm" then "pillar" else world.hazard,
		rule = rule,
		-- The tide needs the edges for itself.
		across = if rule == "tide" then math.min(6, Phrases.ACROSS[level]) else Phrases.ACROSS[level],
		up = Phrases.UP[level],
	}
end

-- The points of a phrase, sixteenth by sixteenth (and one more: where the next one begins). It starts where the
-- hand stands and falls into its own shape within half a bar.
local function points(
	row: Phrases.Phrase,
	hand: Hand,
	verse: Verse,
	part: number
): ({ { number } }, { { number } }?)
	local run = Phrases.RUN[verse.level] / 2
	local function place(path: Phrases.Path, k: number): (number, number)
		local u = k / (2 * BAR)
		local x, y = path(if row.long then (u + part) / 2 else u)
		return x * hand.mx * verse.across, y * hand.my * verse.up
	end
	local x0, y0 = place(row.path, 0)
	local offX, offY = hand.x - x0, hand.y - y0
	local path, side = {}, if row.side then {} else nil
	local lastX, lastY = hand.x, hand.y
	for k = 0, 2 * BAR do
		local fade = if k < BAR then (1 - k / BAR) * (1 - k / BAR) else 0
		local x, y = place(row.path, k)
		x, y = x + offX * fade, y + offY * fade
		local dx, dy = x - lastX, y - lastY
		local distance = math.sqrt(dx * dx + dy * dy)
		if distance > run then
			x, y = lastX + dx / distance * run, lastY + dy / distance * run
		end
		lastX, lastY = x, y
		path[k + 1] = { x, y }
		if side then
			local sx, sy = place(row.side :: any, k)
			side[k + 1] = { sx + offX * fade, sy + offY * fade }
		end
	end
	return path, side
end

-- Strings `count` stars on a line, evenly over the eighth that begins at its point `j`.
local function strand(
	draft: Draft,
	line: { { number } },
	j: number,
	t: number,
	count: number,
	online: boolean,
	spare: boolean?
)
	for index = 0, count - 1 do
		local at = index * 2 / count
		local whole = math.floor(at)
		local p, q, f = line[j + whole], line[math.min(j + whole + 1, #line)], at - whole
		local x, y = p[1] + (q[1] - p[1]) * f, p[2] + (q[2] - p[2]) * f
		add(draft, "star", t + index * STEP / count, x, y, online).spare = spare
	end
end

local TWOS = { ["*"] = 2, x = 2, ["1"] = 1, D = 4 }

-- Hangs a phrase from step `from` on. `gate`: its first eighth belongs to the floor it starts in.
local function lay(
	draft: Draft,
	phrase: Phrases.Phrase,
	hand: Hand,
	verse: Verse,
	from: number,
	part: number,
	gate: boolean
)
	local path, side = points(phrase, hand, verse, part)
	local free = Phrases.FREE[verse.level]
	local more = if verse.rule == "thick" then 2 else 1 -- Heavy Air
	for k = 1, BAR do
		local t, j = (from + k - 1) * STEP, 2 * k - 1
		local p, s = path[j], if side then side[j] else nil
		draft.line[2 * (from + k) - 1], draft.line[2 * (from + k)] = p, path[j + 1]
		if gate and k == 1 then
			continue
		end
		if letter(phrase.rings, k) == "o" then
			add(draft, "ring", t, p[1], p[2], true)
		end
		local star = letter(phrase.stars, k)
		if TWOS[star] then
			strand(draft, path, j, t, TWOS[star] * more, true)
		elseif star == "O" then
			bunch(draft, t, p[1], p[2], true)
		elseif star == "J" then
			jewel(draft, t, p[1], p[2])
		end
		if side and s then
			if star == "+" or star == "x" then
				strand(draft, side, j, t, 2 * more, false, if star == "x" then true else nil)
			elseif star == "Q" then
				bunch(draft, t, s[1], s[2], false)
			end
		end
		hazards(draft, verse.hazard, free, letter(phrase.hazards, k), t, p, s)
	end
	local last = path[2 * BAR + 1]
	hand.x, hand.y = last[1], last[2]
end

-- Turns the hand so that the phrase starts as near as possible to where the line stands.
local function turn(draft: Draft, row: Phrases.Phrase, hand: Hand, verse: Verse)
	local x, y = row.path(0)
	local best, ways = math.huge, {}
	for _, way in { { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } } do
		local dx, dy = x * way[1] * verse.across - hand.x, y * way[2] * verse.up - hand.y
		-- Within a stud and a half is as good: more ways to fly the same phrase.
		local distance = math.floor(math.sqrt(dx * dx + dy * dy) / 1.5)
		if distance < best then
			best, ways = distance, { way }
		elseif distance == best then
			table.insert(ways, way)
		end
	end
	local way = ways[draft.rng:Int(1, #ways)]
	hand.mx, hand.my = way[1], way[2]
end

local function answer(row: Phrases.Phrase, hand: Hand)
	if row.answer == "mirror" or row.answer == "turn" then
		hand.mx = -hand.mx
	end
	if row.answer == "flip" or row.answer == "turn" then
		hand.my = -hand.my
	end
end

-- A phrase for this verse that was not flown lately, with the number of rings the climb still owes.
local function choose(
	draft: Draft,
	verse: Verse,
	recent: { string },
	rings: number,
	room: number
): Phrases.Phrase
	local rows, weights, spare, spareWeights = {}, {}, {}, {}
	for _, row in Phrases.List do
		local below = verse.level - row.level
		if below < 0 or below > 2 or table.find(recent, row.id) or (row.long and room < 2) then
			continue
		end
		local weight = 3 - below
		if row.side and (verse.rule == "twins" or verse.world == "plush") then
			weight *= 3
		end
		table.insert(spare, row)
		table.insert(spareWeights, weight)
		if countOf(row.rings, "o") == rings then
			table.insert(rows, row)
			table.insert(weights, weight)
		end
	end
	if #rows < 2 then
		rows, weights = spare, spareWeights
	end
	return rows[draft.rng:Weighted(weights)]
end

-- The way back to the middle: a bent line of so many eighths into the next gate or up to the top.
local function runUp(
	draft: Draft,
	hand: Hand,
	verse: Verse,
	from: number,
	steps: number,
	gate: boolean,
	last: boolean
)
	-- A verse too short for a phrase is one wide swing.
	local bend = if gate then 0.9 elseif steps >= 6 then (steps - 4) / 8 * 0.8 else 0
	local side, up = if draft.rng:Chance(0.5) then 1 else -1, if draft.rng:Chance(0.5) then 1 else -1
	local line = {}
	for j = 0, 2 * steps do
		local u = j / (2 * steps)
		local out = curves.hop(u) * bend
		line[j + 1] = {
			hand.x * (1 - u) + side * out * verse.across,
			hand.y * (1 - u) + up * out * verse.up * 0.6,
		}
	end
	for k = 0, steps - 1 do
		local j, t, left = 2 * k + 1, (from + k) * STEP, steps - k
		local p = line[j]
		draft.line[2 * (from + k) + 1], draft.line[2 * (from + k) + 2] = p, line[j + 1]
		if (gate and k == 0) or (left == 1 and last) then
			continue -- the floor has its own ring; and a breath before the rings fire
		end
		-- Every second beat, and every beat when it gets close.
		if left % 2 == 0 and (left <= 4 or left % 4 == 0) then
			add(draft, "ring", t, p[1], p[2], true)
		end
		strand(draft, line, j, t, if verse.rule == "thick" then 4 else 2, true)
		if gate and steps >= 6 and k == steps // 2 then
			hazards(draft, verse.hazard, Phrases.FREE[verse.level], "m", t, p)
		end
	end
	hand.x, hand.y = 0, 0
end

-- ─── The climb ───────────────────────────────────────────────────────────────────────

-- The short way round: no step in the window is longer than half of it.
function Course.across(x: number): number
	local around = Config.PLANET
	return x - math.floor(x / around + 0.5) * around
end

function Course.climb(plan: Plan): Course
	local top, seconds = plan.top, plan.climb
	local function place(t: number): number
		local z = Laws.climbAt(t / seconds, top, seconds)
		return math.min(math.floor(z + 1e-6) + 1, Laws.LAST_PLACE)
	end
	local function ruleAt(t: number): string?
		if plan.rule then
			return plan.rule
		end
		local rule = SkyRules.ofZone(Laws.zone(place(t)))
		return if rule then rule.id else nil
	end
	local draft: Draft = {
		rng = Rng.new(Rng.seed(plan.seed, "climb")),
		items = {},
		line = {},
		seconds = seconds,
		place = place,
		shift = function(x: number, t: number): number
			local rule = ruleAt(t)
			if rule == "tide" then
				return x + Config.TIDE.studs * curves.sin(t / Config.TIDE.seconds)
			elseif rule == "planet" then
				return Course.across(x + Config.PLANET_TURN * t / STEP)
			end
			return x
		end,
		rings = 0,
	}

	-- The verses: where each begins, and whether a gate stands there.
	local count = math.floor(seconds / STEP + 0.5)
	local marks: { { step: number, gate: number? } } = { { step = Config.FIRST / STEP } }
	if top > 8 then
		table.insert(marks, { step = Laws.WARP / STEP, gate = place(Laws.WARP) })
	end
	for _, floor in Laws.crossings(top, seconds) do
		local step = math.floor(floor.t / STEP + 0.5)
		if step - marks[#marks].step >= 2 then
			table.insert(marks, { step = step, gate = floor.place })
		end
	end
	table.insert(marks, { step = count })

	for j = 1, 2 * marks[1].step do
		draft.line[j] = { 0, 0 }
	end
	local hand: Hand = { x = 0, y = 0, mx = 1, my = 1 }
	local recent: { string } = {}
	for index = 1, #marks - 1 do
		local from, to, gate = marks[index].step, marks[index + 1].step, marks[index].gate
		local last = index == #marks - 1
		local verse = verseOf(place(from * STEP), plan.rule)
		if gate then
			local ring = add(draft, "ring", from * STEP, 0, 0, true)
			ring.gate = gate
			jewel(draft, from * STEP, 0, 0)
		end
		if index == 1 and top > 8 then
			-- The warp: a tunnel of rings that winds around the middle.
			for j = 2 * from, 2 * to - 1 do
				local u = j / (2 * BAR)
				local x, y = 3 * curves.sin(u), 2 * (curves.cos(u) - curves.cos(from / BAR))
				draft.line[j + 1] = { x, y }
				if j % 4 == 0 then
					add(draft, "ring", j * HALF, x, y, true)
				end
				add(draft, "star", j * HALF, x, y, true)
			end
			hand.x, hand.y = 0, 0
			continue
		end
		if index == 1 and to - from >= 12 then
			-- The first bar line lies half a bar away: straight up until there.
			for j = 2 * from, 2 * from + 7 do
				draft.line[j + 1] = { 0, 0 }
				if j == 2 * from + 4 then
					add(draft, "ring", j * HALF, 0, 0, true)
				end
				add(draft, "star", j * HALF, 0, 0, true)
			end
			from += 4
		end

		local phrases = if to - from < 12 then 0 else (to - from - 4) // BAR
		local slot, question = 1, nil :: Phrases.Phrase?
		while slot <= phrases do
			local first = gate ~= nil and slot == 1
			local part = 0
			local phrase: Phrases.Phrase
			if first then
				phrase = Phrases.ById[Phrases.SIGNATURE[verse.world]]
				turn(draft, phrase, hand, verse)
				question = phrase
			elseif
				question
				and draft.rng:Chance(if question.long then 1 elseif verse.level <= 4 then 0.75 else 0.5)
			then
				phrase = question
				if phrase.long then
					part = 1
				else
					answer(phrase, hand)
				end
				question = nil
			else
				local ends = (from + BAR) * STEP
				local owed = math.floor(RINGS * ends - draft.rings + 0.5)
				phrase = choose(draft, verse, recent, math.clamp(owed, 2, 4), phrases - slot + 1)
				turn(draft, phrase, hand, verse)
				question = phrase
			end
			if part == 0 then
				table.insert(recent, 1, phrase.id)
				recent[5] = nil :: any
			end
			lay(draft, phrase, hand, verse, from, part, first)
			from += BAR
			slot += 1
		end
		runUp(draft, hand, verse, from, to - from, gate ~= nil and phrases == 0, last)
	end
	draft.line[2 * count + 1] = { 0, 0 }
	for j, p in draft.line do
		draft.line[j] = { tenths(draft.shift(p[1], (j - 1) * HALF)), tenths(p[2]) }
	end
	return finish(draft)
end

-- ─── The dive ────────────────────────────────────────────────────────────────────────

-- The line home, u from 0 to 1 over the eight glow rings.
local DIVES: { Phrases.Path } = {
	function(u)
		return curves.sin(1.5 * u), curves.cos(u) * 0.6
	end,
	function(u)
		return curves.sin(1.25 * u), -curves.cos(1.25 * u)
	end,
	function(u)
		return curves.cos(u / 2), 1 - 2 * curves.hop(u)
	end,
	function(u)
		return curves.sin(u), curves.sin(2 * u) * 0.9
	end,
	function(u)
		return (1 - 0.8 * u) * curves.cos(1.5 * u), (1 - 0.8 * u) * curves.sin(1.5 * u)
	end,
	curves.through({ { -0.9, 0.7 }, { 0.9, 0.3 }, { -0.8, -0.2 }, { 0.6, -0.7 }, { 0, 0 } }),
}

function Course.dive(plan: Plan, metres: number, coat: string?): Course
	local z = Laws.z(metres)
	local seconds = plan.dive or Laws.diveSeconds(z)
	local peak = math.min(math.floor(z + 1e-6) + 1, Laws.LAST_PLACE)
	local draft: Draft = {
		rng = Rng.new(Rng.seed(plan.seed, "dive")),
		items = {},
		line = {},
		seconds = seconds,
		place = function()
			return peak
		end,
		shift = function(x: number): number
			return x
		end,
		rings = 0,
	}
	local level = Phrases.LEVELS[peak] or 6
	local path = DIVES[draft.rng:Int(1, #DIVES)]
	local mx = if draft.rng:Chance(0.5) then 1 else -1
	local my = if draft.rng:Chance(0.5) then 1 else -1
	local span = seconds - Config.OPEN - Config.FIRST
	local function at(u: number): (number, number)
		local x, y = path(u)
		return x * mx * Phrases.ACROSS[level], y * my * Phrases.UP[level]
	end

	-- With weather the line keeps to one side around the middle of the way: the cell flies on the other.
	local side = 1
	if coat then
		local sum = 0
		for index = 3, 5 do
			sum += (at((index - 1) / (Config.GLOW - 1)))
		end
		side = if sum >= 0 then 1 else -1
	end
	local function line(u: number): (number, number)
		local x, y = at(u)
		if coat then
			-- 0 far from rings 3 to 5, 1 at them, soft in between
			local near = math.clamp(2.2 - math.abs(u - 3 / 7) * 7, 0, 1)
			local held = side * math.max(math.abs(x), 5)
			x += (held - x) * near
		end
		return x, y
	end

	for j = 0, math.floor(seconds / HALF + 0.5) do
		local x, y = line(math.clamp((j * HALF - Config.FIRST) / span, 0, 1))
		-- In from the middle, and back to it when the scarf is open.
		local ease = math.min(1, j * HALF / Config.FIRST, (seconds - j * HALF) / Config.OPEN)
		draft.line[j + 1] = { tenths(x * ease), tenths(y * ease) }
	end
	for index = 1, Config.GLOW do
		local t = math.floor((Config.FIRST + span * (index - 1) / (Config.GLOW - 1)) / STEP + 0.5) * STEP
		local x, y = line((t - Config.FIRST) / span)
		add(draft, "glow", t, x, y, true)
		if coat and index == 3 then
			local cell = add(draft, "cell", t, -side * 8, 0, false)
			cell.size, cell.stay = Config.CELL, Config.CELL_SECONDS
		end
	end
	return finish(draft)
end

-- ─── The line ────────────────────────────────────────────────────────────────────────

-- Where the ring line is at any moment (straight between the sixteenths): the way Bolt pulls the body. On the Tiny
-- Planet it leaves at one edge and comes in at the other.
function Course.lineAt(course: Course, t: number): (number, number)
	local line = course.line
	local at = math.clamp(t / HALF, 0, #line - 1)
	local index = math.min(math.floor(at), #line - 2)
	local a, b, f = line[index + 1], line[index + 2], at - index
	local x = a[1] + Course.across(b[1] - a[1]) * f
	return Course.across(x), a[2] + (b[2] - a[2]) * f
end

return Course
