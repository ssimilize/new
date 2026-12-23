--!strict
--[[
	Tally: the score of a running flight: chain, Fever, tricks, stars. The phone and the server feed it the same
	items in the same order and get the same sum; only how they know that an item was caught differs.

		local tally = Tally.new(plan, function(place) return stars end)
		Tally.touches(tally, item, x, y)            is the body near enough, with everything that is on?
		local stars, what = Tally.pass(tally, item, caught)
		local use = Tally.trick(tally, 2, 7.31)     the second crew pet at second 7.31, or nil: not yet
		now = Tally.advance(tally, now, dt)         the course clock: half as fast inside a Slow cloud

	Order: every item up to a moment, then the tricks of that moment. A trick holds for items with a later t.
	`what` is star, ring, fever (the ring that lit it), miss, hit, smash, swallow, glow, cell, or nil for nothing.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Laws = require(ReplicatedStorage.Content.Laws)
local Tricks = require(ReplicatedStorage.Content.Tricks)
local Config = require(script.Parent.Config)
local Rules = require(script.Parent.Rules)

type Window = { id: string, from: number, to: number, strength: number }
export type Use = {
	slot: number,
	id: string, -- what happens; a Copycat shows the trick she copies
	strength: number,
	amount: number, -- seconds or a count, before the duet
	t: number,
	duet: boolean,
	long: boolean, -- it has had its half more
	window: Window?,
}
export type Tally = {
	plan: Rules.Plan,
	worth: (number) -> number,
	chain: number,
	run: number, -- like the chain, but Fever does not empty it
	best: number, -- the longest run
	fever: number, -- on up to this second
	fevers: number, -- how often the chain lit it
	rings: number, -- that push: caught, and out of an Updraft
	ringsOf: number,
	missed: number, -- under No Ceiling
	hits: number,
	caught: number,
	of: number, -- stars one careful body could catch
	plain: number, -- their sum, with Fever and Bloom
	places: { [number]: { caught: number, of: number } },
	glow: number,
	charged: boolean,
	over: number?, -- No Ceiling ended here
	windows: { Window },
	ready: { number }, -- by crew slot: from this second on
	lasso: number,
	bubbles: { { left: number, to: number } },
	last: string?, -- what a Copycat would do
	use: Use?, -- the newest
	duets: { [number]: boolean }, -- crew slots
}

local Tally = {}

function Tally.new(plan: Rules.Plan, worth: ((number) -> number)?): Tally
	return {
		plan = plan,
		worth = worth or Laws.starValue,
		chain = plan.chain,
		run = plan.chain,
		best = plan.chain,
		fever = 0,
		fevers = 0,
		rings = 0,
		ringsOf = 0,
		missed = 0,
		hits = 0,
		caught = 0,
		of = 0,
		plain = 0,
		places = {},
		glow = 0,
		charged = false,
		windows = {},
		ready = table.create(#plan.crew, 0),
		lasso = 0,
		bubbles = {},
		duets = {},
	}
end

-- ─── What is on ──────────────────────────────────────────────────────────────────────

-- The strength of a trick that lasts at second `t`, or nil.
function Tally.active(tally: Tally, id: string, t: number): number?
	for _, window in tally.windows do
		if window.id == id and t > window.from and t <= window.to then
			return window.strength
		end
	end
	return nil
end

-- Studs from the body to an item that still count at the item's moment; huge = from anywhere.
function Tally.reach(tally: Tally, item: any): number
	local kind, t = item.kind, item.t
	if kind == "hazard" then
		return item.size + Config.BODY
	elseif item.line and Tally.active(tally, "bolt", t) then
		return math.huge
	elseif kind == "star" then
		if Tally.active(tally, "blackhole", t) then
			return math.huge
		end
		return if t <= tally.fever then Config.FEVER_REACH else Config.STAR_REACH
	elseif kind == "ring" then
		if tally.lasso > 0 then
			return math.huge
		end
		local float = Tally.active(tally, "float", t)
		return Config.RING_REACH * (if float then Tricks.FLOAT_SCALE[float] else 1)
	elseif kind == "cell" then
		return item.size
	end
	return Config.RING_REACH
end

-- A mirrored twin flies along: a catch counts at -x too.
function Tally.twin(tally: Tally, item: any): boolean
	return item.kind ~= "hazard"
		and (Tally.active(tally, "echo", item.t) ~= nil or Rules.ruleAt(tally.plan, item.place) == "twins")
end

-- Studs across, the short way round where the sky is a tiny planet.
function Tally.across(tally: Tally, item: any, dx: number): number
	if Rules.ruleAt(tally.plan, item.place) == "planet" then
		return dx - math.floor(dx / Config.PLANET + 0.5) * Config.PLANET
	end
	return dx
end

-- Is a body at x, y near enough to this item at its moment?
function Tally.touches(tally: Tally, item: any, x: number, y: number): boolean
	local reach = Tally.reach(tally, item)
	if reach == math.huge then
		return true
	end
	local dx, dy = Tally.across(tally, item, x - item.x), y - item.y
	if dx * dx + dy * dy <= reach * reach then
		return true
	elseif Tally.twin(tally, item) then
		dx = Tally.across(tally, item, -x - item.x)
		return dx * dx + dy * dy <= reach * reach
	end
	return false
end

-- Seconds between two moments that lie under a Slow cloud.
function Tally.slowed(tally: Tally, from: number, to: number): number
	local seconds = 0
	for _, window in tally.windows do
		if window.id == "cloud" then
			seconds += math.max(0, math.min(to, window.to) - math.max(from, window.from))
		end
	end
	return seconds
end

-- The course clock after `dt` real seconds.
function Tally.advance(tally: Tally, now: number, dt: number): number
	for _, window in tally.windows do
		if window.id == "cloud" and now >= window.from and now < window.to and dt > 0 then
			local step = math.min(dt / 2, window.to - now)
			now += step
			dt -= 2 * step
		end
	end
	return now + dt
end

-- ─── Items ───────────────────────────────────────────────────────────────────────────

local function pay(tally: Tally, item: any, count: number): number
	local stars = tally.worth(item.place) * count
	if item.t <= tally.fever then
		stars *= Config.FEVER_STARS
	end
	if Tally.active(tally, "bloom", item.t) then
		stars *= 2
	end
	tally.plain += stars
	return stars
end

-- One more ring in the chain; true when it lights the Fever.
local function link(tally: Tally, t: number): boolean
	tally.rings += 1
	tally.chain += 1
	tally.run += 1
	tally.best = math.max(tally.best, tally.run)
	if tally.chain < Config.FEVER_AT then
		return false
	end
	tally.chain -= Config.FEVER_AT
	tally.fever = math.max(tally.fever, t) + Config.FEVER_SECONDS
	tally.fevers += 1
	return true
end

local function halve(tally: Tally)
	tally.chain //= 2
	tally.run //= 2
end

local function count(tally: Tally, item: any, caught: boolean)
	local row = tally.places[item.place]
	if not row then
		row = { caught = 0, of = 0 }
		tally.places[item.place] = row
	end
	if not item.spare then
		tally.of += 1
		row.of += 1
	end
	if caught then
		tally.caught += 1
		row.caught += 1
	end
end

-- An item goes by. `caught`: the body was near enough (a hazard: it was touched). Returns the stars and what it was.
function Tally.pass(tally: Tally, item: any, caught: boolean): (number, string?)
	if tally.over then
		return 0, nil
	end
	local kind, t = item.kind, item.t
	if kind == "hazard" then
		if Tally.active(tally, "slam", t) then
			return pay(tally, item, Tricks.SLAM_STARS), "smash"
		elseif not caught or Tally.active(tally, "bolt", t) then
			return 0, nil
		end
		for _, bubble in tally.bubbles do
			if bubble.left > 0 and t <= bubble.to then
				bubble.left -= 1
				return pay(tally, item, Tricks.BUBBLE_STARS), "swallow"
			end
		end
		tally.hits += 1
		halve(tally)
		return 0, "hit"
	elseif kind == "glow" then
		tally.glow += if caught then 1 else 0
		return 0, if caught then "glow" else nil
	elseif kind == "cell" then
		tally.charged = tally.charged or caught
		return 0, if caught then "cell" else nil
	end

	caught = caught or Tally.reach(tally, item) == math.huge
	if kind == "star" then
		count(tally, item, caught)
		if caught then
			return pay(tally, item, 1), "star"
		end
		return 0, nil
	end

	tally.ringsOf += 1
	tally.lasso = math.max(0, tally.lasso - 1)
	if caught then
		return 0, if link(tally, t) then "fever" else "ring"
	end
	halve(tally)
	if Rules.ruleAt(tally.plan, item.place) == "endless" then
		tally.missed += 1
		if tally.missed >= Config.ENDLESS_MISSES then
			tally.over = t
		end
	end
	return 0, "miss"
end

-- ─── Tricks ──────────────────────────────────────────────────────────────────────────

-- Puts so many seconds, rings or hazards of a trick on.
local function start(tally: Tally, use: Use, amount: number, t: number)
	local id = use.id
	if id == "comet" then
		tally.fever = math.max(tally.fever, t) + amount
	elseif id == "updraft" then
		for _ = 1, amount do
			link(tally, t)
		end
	elseif id == "lasso" then
		tally.lasso += amount
	elseif id == "bubble" then
		table.insert(tally.bubbles, { left = amount, to = t + Tricks.BUBBLE_SECONDS })
	else
		-- Under a cloud the course runs at half speed: half as long on its clock.
		local seconds = if id == "cloud" then amount / 2 else amount
		local window = use.window
		if window and window.to >= t then
			window.to += seconds
		else
			window = { id = id, from = t, to = t + seconds, strength = use.strength }
			use.window = window
			table.insert(tally.windows, window :: Window)
		end
	end
end

local function half(use: Use): number
	local more = use.amount * (Tricks.DUET_LONGER - 1)
	return if Tricks.ById[use.id].by == "time" then more else math.ceil(more)
end

-- The crew pet in `slot` does her trick. nil: nobody sits there, or she is not ready.
function Tally.trick(tally: Tally, slot: number, t: number): Use?
	local pet = tally.plan.crew[slot]
	if not pet or tally.over or t < tally.ready[slot] - Config.GRACE then
		return nil
	end
	local strength = pet.strength
	local id, amount = pet.trick, Tricks.ById[pet.trick].values[strength]
	if id == "copy" then
		if tally.last then
			id = tally.last
			amount = Tricks.ById[id].values[strength]
		else
			id = "echo"
		end
	else
		tally.last = id
	end
	tally.ready[slot] = t + Tricks.COOLDOWN[strength]

	local before = tally.use
	local duet = before ~= nil and before.slot ~= slot and t - before.t <= Tricks.DUET
	local use: Use =
		{ slot = slot, id = id, strength = strength, amount = amount, t = t, duet = duet, long = duet }
	tally.use = use
	if before and duet then
		tally.duets[before.slot], tally.duets[slot] = true, true
		if not before.long then
			before.long = true
			start(tally, before, half(before), t)
		end
	end
	start(tally, use, if duet then amount + half(use) else amount, t)
	return use
end

-- Seconds until the pet in `slot` is ready again.
function Tally.wait(tally: Tally, slot: number, t: number): number
	return math.max(0, (tally.ready[slot] or 0) - t)
end

return Tally
