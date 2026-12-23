--[[
	Flight, server: one running flight for each player, judged while it flies and paid in one step.

	Save      flights, last (stars of the last normal flight before factors: the price of a wish)
	Session   next = { id, seed }, running = false | { id, by, leg }
	Global    flyers.u<id> = { at, top, seconds, leg, crew, trail } for the eyes of others
	Actions   Report, Top, Pick, Land            Event   Settled
	Topics    Started, Topped, Landed
	API       README.md. What happens when something is late, lost or forged: design/CORE_LOOP.md sections 1, 6, 10.

	A flight goes through climb (crest) -> top (pick) -> dive (finish). Whatever ends it early, a leaving player, 30
	seconds of silence, a shutdown, goes the same way with the missing steps filled in. `finish` never yields and
	closes the flight before it pays, so a flight can never be paid twice.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Trails = require(replicated.Content.Trails)
local Providers = require(replicated.Packages.Providers)
local shared = replicated.Systems.Flight
local Config = require(shared.Config)
local Course = require(shared.Course)
local Judge = require(shared.Judge)
local Rules = require(shared.Rules)
local Scripts = require(shared.Scripts)

local Flight = {
	Name = "Flight",
	Dependencies = { "Pets", "Worlds", "Eggs" },
	Profile = {
		Version = 1,
		Default = function()
			return { flights = 0, last = 0 }
		end,
	},
}

export type Options = {
	by: string,
	base: number,
	id: number?,
	seed: number?,
	jumpers: { string }?,
	crew: { { line: string, trick: string?, strength: number? } }?,
	shine: { string }?,
	chain: number?,
	full: boolean?,
	factor: number?,
	opens: boolean?,
	egg: any, -- { size?, line?, counts? } | false | nil
	nest: boolean?, -- false: no choice of nests, the best one is taken
	pay: number?,
	seconds: { climb: number?, top: number?, dive: number? }?,
	rule: string?,
	script: string?,
}

type Running = {
	plan: Rules.Plan,
	options: Options,
	judge: Judge.Judge,
	pot: number, -- 1 + shine + coats + shares: the multiplier without its factors
	crew: { string },
	born: number, -- server second of the start
	since: number, -- ... of the leg that flies
	heard: number, -- ... of the last call
	third: number, -- course time of the third ring: from there on the egg counts for the promise
	leg: number,
	counts: boolean,
	top: any, -- the answer to Top, kept for a repeat
	pick: any, -- the answer to Pick
}

local ctx, Pets, Worlds, Eggs
local flights: { [any]: Running } = {}
local kept: { [any]: { id: number, result: any } } = {} -- the last Result, for a Land whose answer got lost
local factors = Providers.new("Flight.StarFactor")
local shares = Providers.new("Flight.StarShare")
local worn = Providers.new("Flight.Trail")

-- ─── Flights ahead ───────────────────────────────────────────────────────────────────

local function deal(id: number)
	return { id = id, seed = ctx.Rng:Int(1, 2 ^ 31) }
end

function Flight:Next(player): { id: number, seed: number }
	return table.clone(ctx:Session(player).next)
end

-- Takes the flight that was dealt and deals the next one.
function Flight:Spend(player): { id: number, seed: number }
	local session = ctx:Session(player)
	local spent = session.next
	session.next = deal(spent.id + 1)
	ctx:DirtySession(player, "next")
	return spent
end

-- ─── The steps ───────────────────────────────────────────────────────────────────────

-- What another system does here may fail: the flight still ends, and its stars are paid.
local function safely(what: string, fn: (...any) -> any, ...: any): any
	local ok, answer = pcall(fn, ...)
	if ok then
		return answer
	end
	warn(string.format("[Flight] %s failed, the flight goes on: %s", what, tostring(answer)))
	return nil
end

local function flyer(player, value: any)
	ctx:Global().flyers["u" .. player.UserId] = value
	ctx:DirtyGlobal("flyers", "u" .. player.UserId)
end

local function running(player, value: any)
	ctx:Session(player).running = value
	ctx:DirtySession(player, "running")
end

-- The newest second of the running leg that can be true.
local function latest(flight: Running): number
	return ctx:Exact() - flight.since + Config.EARLY
end

-- The climb is over at second `t`: how high, what it opened, which nest is meant.
local function crest(player, flight: Running, t: number)
	local plan, tally = flight.plan, flight.judge.tally
	Judge.close(flight.judge, t)
	local over = tally.over
	local whole = t >= plan.climb - 0.02 or (over ~= nil and t >= over - 0.02)
	local metres = if whole then Rules.metres(plan, tally.rings) else Rules.brokenOff(plan, t)
	local place = Laws.place(metres)
	local reached = if plan.opens then safely("Worlds:Reach", Worlds.Reach, Worlds, player, metres) else nil
	flight.counts = t >= flight.third
	flight.top = {
		metres = metres,
		place = place,
		rings = tally.rings,
		record = reached ~= nil and reached.record,
		opened = if reached then reached.opened else {},
		nest = safely("Eggs:DefaultNest", Eggs.DefaultNest, Eggs, player, place) or 1,
	}
	ctx.Bus:Publish("Topped", player, {
		id = plan.id,
		by = plan.by,
		metres = metres,
		place = place,
		rings = tally.rings,
	})
end

-- The nest is chosen and the way down begins now. `nest` nil or never passed: the default.
local function pick(player, flight: Running, nest: number?, seen: string?)
	local plan, top = flight.plan, flight.top
	local egg = flight.options.egg
	if not nest or not safely("Eggs:MayPick", Eggs.MayPick, Eggs, player, nest, top.place) then
		nest = top.nest
	end
	local coat = if egg == false
		then nil
		else safely(
			"Eggs:Weather",
			Eggs.Weather,
			Eggs,
			player,
			nest,
			seen,
			Rules.ruleAt(plan, top.place) == "storm"
		)
	local dive = Course.dive(plan, top.metres, coat)
	Judge.dive(flight.judge, dive)
	flight.leg = 2
	flight.since = ctx:Exact()
	flight.pick = {
		nest = nest,
		coat = coat or false,
		size = if egg and egg.size then egg.size else safely("Eggs:Size", Eggs.Size, Eggs, top.place) or 1,
		seconds = dive.seconds,
	}
	running(player, { id = plan.id, by = plan.by, leg = 2 })
	flyer(player, {
		at = flight.since,
		top = Laws.z(top.metres),
		seconds = dive.seconds,
		leg = 2,
		crew = flight.crew,
		trail = plan.trail,
	})
end

-- Down, one way or another: closes the flight, pays, draws the egg, tells it. Nothing in here yields.
local function finish(player, flight: Running, bullseye: boolean, left: boolean)
	local plan, options, tally = flight.plan, flight.options, flight.judge.tally
	local top, nest = flight.top, flight.pick

	local duets, rules = {}, {}
	for slot, row in plan.crew do
		if tally.duets[slot] then
			table.insert(duets, row.line)
		end
	end
	for place, seen in tally.places do
		local rule = Rules.ruleAt(plan, place)
		if rule then
			local row = rules[rule] or { caught = 0, of = 0 }
			row.caught += math.min(seen.caught, seen.of) -- stars beside others are gifts
			row.of += seen.of
			rules[rule] = row
		end
	end
	local result = {
		id = plan.id,
		by = plan.by,
		left = left,
		metres = top.metres,
		place = top.place,
		record = top.record,
		stars = options.pay or Rules.stars(plan, tally.plain, bullseye),
		plain = tally.plain,
		caught = tally.caught,
		of = tally.of,
		rings = tally.rings,
		ringsOf = tally.ringsOf,
		run = tally.best,
		fevers = tally.fevers,
		duets = duets,
		full = options.full == true,
		jumpers = options.jumpers or {},
		crew = flight.crew,
		nest = nest.nest,
		size = nest.size,
		glow = tally.glow,
		coat = tally.charged and nest.coat,
		bullseye = bullseye,
		counts = flight.counts,
		rules = rules,
		egg = false :: any,
	}

	flights[player] = nil
	kept[player] = { id = plan.id, result = result }
	running(player, false)
	flyer(player, nil)

	Pets:AddStars(player, result.stars, plan.by)
	local egg = options.egg
	if egg ~= false then
		result.egg = safely("Eggs:Draw", Eggs.Draw, Eggs, player, {
			nest = result.nest,
			size = result.size,
			glow = result.glow,
			coat = result.coat,
			counts = result.counts and not (egg and egg.counts == false),
			line = if egg then egg.line else nil,
		}) or false
	end
	local save = ctx:Section(player)
	save.flights += 1
	ctx:Dirty(player, "flights")
	if plan.by == "jump" and not left then
		save.last = math.floor(tally.plain * flight.pot)
		ctx:Dirty(player, "last")
	end
	ctx.Bus:Publish("Landed", player, result)
	ctx:RequestSave(player)
	return result
end

-- ─── API ─────────────────────────────────────────────────────────────────────────────

function Flight:Running(player): string?
	local flight = flights[player]
	return if flight then flight.plan.by else nil
end

function Flight:Last(player): number
	local save = ctx:Section(player)
	return if save then save.last else 0
end

-- fn(player, by) -> factor, multiplied: a morning wind.
function Flight:RegisterStarFactor(name: string, fn)
	return factors:Register(name, fn)
end

-- fn(player, by) -> share, added to shine and coats in one pot.
function Flight:RegisterStarShare(name: string, fn)
	return shares:Register(name, fn)
end

-- fn(player) -> the id of the trail this player wears, or nil. The first answer counts.
function Flight:RegisterTrail(name: string, fn)
	return worn:Register(name, fn)
end

-- Ends a flight as if the player had left: what was judged so far counts, the default nest, no Bullseye.
function Flight:Settle(player)
	local flight = flights[player]
	if not flight then
		return nil
	end
	if not flight.top then
		crest(player, flight, math.clamp(ctx:Exact() - flight.since, 0, flight.plan.climb))
	end
	if not flight.pick then
		pick(player, flight)
	end
	return finish(player, flight, false, true)
end

-- True when a new flight may begin. One that only waits for a Land that never came is settled for it.
function Flight:Clear(player): boolean
	local flight = flights[player]
	if not flight then
		return true
	elseif not flight.pick or ctx:Exact() < flight.since + flight.pick.seconds then
		return false
	end
	ctx.Net:Fire(player, "Settled", self:Settle(player))
	return true
end

-- The climb begins now. Returns the plan both sides fly, or nil and a sentence why not.
function Flight:Fly(player, options: Options): (Rules.Plan?, string?)
	if not self:Clear(player) then
		return nil, "You are still in the air."
	end

	local crew, lines, aboard = {}, {}, table.clone(options.jumpers or {})
	for _, row in options.crew or {} do
		local line = Lines.ById[row.line]
		table.insert(lines, row.line)
		table.insert(aboard, row.line)
		table.insert(crew, {
			line = row.line,
			trick = row.trick or line.trick,
			strength = row.strength or Pets:Form(player, row.line),
		})
	end
	local dealt = if options.id and options.seed
		then { id = options.id, seed = options.seed }
		else self:Spend(player)
	local pot = 1
		+ Pets:Shine(player, options.shine or aboard)
		+ Eggs:CoatShare(player)
		+ shares:Sum(player, options.by)
	local trail = worn:List(player)[1]
	local plan = Rules.plan({
		id = dealt.id,
		seed = dealt.seed,
		by = options.by,
		base = options.base,
		chain = options.chain,
		crew = crew,
		multiplier = pot * factors:Product(player, options.by) * (options.factor or 1),
		opens = options.opens,
		rule = options.rule,
		script = options.script,
		seconds = options.seconds,
		trail = if Trails.ById[trail] then trail else nil,
		egg = if options.egg == false then false else nil,
		nest = if options.nest == false or (options.egg and options.egg.line) then false else nil, -- a fixed egg is no choice
	})

	local worth = {}
	for place = 1, Laws.WORLDS do
		worth[place] = Worlds:StarValue(player, place) -- a page counts from the next flight on
	end
	local course = Scripts.climb(plan) or Course.climb(plan)
	local third, ringsSeen = math.huge, 0
	for _, item in course.items do
		if item.kind == "ring" then
			ringsSeen += 1
			if ringsSeen == 3 then
				third = item.t
				break
			end
		end
	end
	local now = ctx:Exact()
	flights[player] = {
		plan = plan,
		options = options,
		judge = Judge.new(plan, course, function(place)
			return worth[place] or Worlds:StarValue(player, place)
		end),
		pot = pot,
		crew = lines,
		born = now,
		since = now,
		heard = now,
		third = third,
		leg = 1,
		counts = false,
		top = nil,
		pick = nil,
	}
	running(player, { id = plan.id, by = plan.by, leg = 1 })
	flyer(
		player,
		{ at = now, top = plan.top, seconds = plan.climb, leg = 1, crew = lines, trail = plan.trail }
	)
	ctx.Bus:Publish("Started", player, { id = plan.id, by = plan.by, base = plan.base, crew = lines })
	return plan, nil
end

-- ─── Calls ───────────────────────────────────────────────────────────────────────────

local GONE = table.freeze({ gone = true })

-- The flight a call means, or nil when it is over.
local function meant(player, id: number): Running?
	local flight = flights[player]
	if flight and flight.plan.id == id then
		flight.heard = ctx:Exact()
		return flight
	end
	return nil
end

local function report(player, args)
	local flight = meant(player, args.id)
	if not flight then
		return GONE
	elseif args.leg ~= flight.leg or (flight.leg == 1 and flight.top) then
		-- A late piece of the climb, or a dive whose nest is not here yet: it keeps everything and asks again.
		return { at = 0 }
	end
	return { at = Judge.feed(flight.judge, args, latest(flight)) }
end

local function top(player, args)
	local flight = meant(player, args.id)
	if not flight then
		return GONE
	elseif not flight.top then
		local newest = latest(flight)
		local at = Judge.feed(flight.judge, args, newest)
		local t = math.min(args.t / 100, flight.plan.climb)
		if t > newest then
			return { wait = t - newest, at = at }
		end
		crest(player, flight, t)
	end
	return flight.top
end

local function choose(player, args)
	local flight = meant(player, args.id)
	if not flight then
		return GONE
	elseif not flight.top then
		return { wait = 0.3 } -- the end of the climb is still on its way
	elseif not flight.pick then
		pick(player, flight, args.nest, args.coat)
	end
	return flight.pick
end

local function land(player, args)
	local flight = meant(player, args.id)
	if not flight then
		local last = kept[player]
		return if last and last.id == args.id then last.result else GONE
	end
	if not flight.top then
		-- Nothing of the top arrived. It is not worth less than what the clock allows.
		local newest = latest(flight)
		if newest < flight.plan.climb then
			return { wait = flight.plan.climb - newest }
		end
		crest(player, flight, flight.plan.climb)
	end
	if not flight.pick then
		pick(player, flight)
	end
	local newest, seconds = latest(flight), flight.pick.seconds
	local at = Judge.feed(flight.judge, args, newest)
	if newest < seconds then
		return { wait = seconds - newest, at = at }
	end
	return finish(player, flight, args.tap ~= nil and math.abs(args.tap) <= Config.BULLSEYE * 1000, false)
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Flight.Init(context)
	ctx = context
	Pets = ctx:GetSystem("Pets")
	Worlds = ctx:GetSystem("Worlds")
	Eggs = ctx:GetSystem("Eggs")
	ctx:Global().flyers = {}

	ctx.Net:Handle("Report", report)
	ctx.Net:Handle("Top", top)
	ctx.Net:Handle("Pick", choose)
	ctx.Net:Handle("Land", land)

	ctx.Bus:Subscribe("Kernel.PlayerLeaving", function(player)
		Flight:Settle(player)
	end)
	ctx:Every(1, function()
		local now = ctx:Exact()
		for player, flight in table.clone(flights) do
			if now - flight.heard > Config.SILENCE or now - flight.born > Config.LONGEST then
				ctx.Net:Fire(player, "Settled", Flight:Settle(player))
			end
		end
	end)
end

function Flight.PlayerAdded(player)
	local session = ctx:Session(player)
	session.next = deal(ctx.Rng:Int(1, 1e6))
	session.running = false
end

function Flight.PlayerRemoving(player)
	flights[player] = nil
	kept[player] = nil
	if ctx:Global().flyers["u" .. player.UserId] then
		flyer(player, nil)
	end
end

return Flight
