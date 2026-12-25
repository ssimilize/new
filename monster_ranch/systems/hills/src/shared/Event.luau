--!strict
--[[
	Event: one Hill from the gong until it sleeps again. Pure: no clock, no services; the server, the bots and the specs drive the same thing.

		Event.new(row, now, rng, called?) -> event
		Event.step(event, now, dt, people) -> { fact }       people = { { user, x, z, size, lights, owns, moved, tap, pull } }: all of the server
		    size, lights   the body one rides and what it holds       moved  studs since the last step
		    tap   scratches since the last step                       pull   seconds held since the last step (already capped)
		    facts, in order: { what = "mood" | "scratched" | "bump" | "ridden" | "found" | "pop" | "given" | "over", ... }
		Event.lonely(event, now) -> boolean          it itches, nobody has touched it yet, and in a moment it lies down again
		Event.wait(event, seconds)                   so much longer: somebody is on her way to it
		Event.at(event.leg, now) -> x, z                     where it is; the client asks the same
		Event.shakes(row, see, now) -> 0..1          how hard it shakes itself just now (Plush Hills)
		Event.count(people) -> spots itching at once
	    see.people = who held an itch or pulled in the last Config.ACTIVE seconds, one at least (NUMBERS.md 21.16): who only stands
	    there, or has gone, makes nothing harder. Whatever is done already stays done when that number changes.
	             Event.share(event, user) -> 0..1

	event.see is all a client is told (state global.Hills.awake):
	  key, line, land, x, z, size 0..3, phase 1..4 (= 4 - size), lights (of its 8), called, people
	  mood    wake     it stands up, looks about, lies down again
	          itch     spots = { 0..100 | false }: how far each one is scratched, false = does not itch (yet)
	          laugh    everybody holds; pulled = 0..100
	          run      as a house from hiding place to hiding place, as a horse along the road; caught = 0..100
	          hide     as a kitten in the grass
	          feast    a kitten among giants; pulled = 0..100 of the helpers have given their Big back
	          home     it grows and goes to its bed
	  at, till    when this mood began and when it is over at the latest
	  leg         { x0, z0, x1, z1, at, till }: it goes from there to there; a new one only every few seconds
]]

local Config = require(script.Parent.Config)

type Any = any

local Event = {}

local min, max, clamp, sqrt, floor = math.min, math.max, math.clamp, math.sqrt, math.floor

local function dist(ax: number, az: number, bx: number, bz: number): number
	return sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

-- The Hills of Plush Hills shake themselves, five seconds, three times in every phase: how hard just now, 0..1.
function Event.shakes(row: Any, see: Any, now: number): number
	if not row.shakes or (see.mood ~= "itch" and see.mood ~= "run" and see.mood ~= "hide") then
		return 0
	end
	local since = now - see.at - 11
	local n = floor(since / 21)
	if n < 0 or n > 2 then
		return 0
	end
	local t = since - n * 21
	return if t < 5 then min(1, t / 0.6) * min(1, (5 - t) / 0.6) else 0
end

-- From the frame of a Hill (front +z) into the world.
function Event.world(row: Any, x: number, z: number): (number, number)
	local a = math.rad(row.turn)
	local c, s = math.cos(a), math.sin(a)
	return row.x + x * c + z * s, row.z - x * s + z * c
end

function Event.at(leg: Any, now: number): (number, number)
	local t = if leg.till > leg.at then clamp((now - leg.at) / (leg.till - leg.at), 0, 1) else 1
	return leg.x0 + (leg.x1 - leg.x0) * t, leg.z0 + (leg.z1 - leg.z0) * t
end

function Event.count(people: number): number
	return if people <= 1 then 1 elseif people == 2 then 2 elseif people <= 4 then 3 else 4
end

-- One or two, a handful, many.
function Event.crowd(people: number): number
	return if people >= 10 then 3 elseif people >= 4 then 2 else 1
end

local function stand(event: Any, now: number, x: number, z: number, seconds: number?)
	event.see.leg = { x0 = x, z0 = z, x1 = x, z1 = z, at = now, till = now + (seconds or 0) }
end

local function go(event: Any, now: number, x: number, z: number, speed: number)
	local fx, fz = Event.at(event.see.leg, now)
	event.see.leg =
		{ x0 = fx, z0 = fz, x1 = x, z1 = z, at = now, till = now + max(0.2, dist(fx, fz, x, z) / speed) }
end

-- What comes at least after this mood, in this size.
local function after(name: string, size: number): number
	local L, left = Config.LEAST, Config.HOME
	if name == "feast" then
		return left
	elseif name == "hide" then
		return left + L.feast
	end
	left += L.feast + L.hide + (size - 1) * (L.run + L.laugh) -- size: how often it still laughs
	return if name == "laugh" then left else left + L.laugh
end

local function mood(event: Any, facts: { Any }, now: number, name: string, seconds: number)
	local see = event.see
	local least = (Config.LEAST :: { [string]: number })[name]
	if least then
		seconds = clamp(event.ends - now - after(name, see.size), math.min(least, seconds), seconds)
	end
	see.mood, see.at, see.till, see.pulled, see.caught = name, now, now + seconds, 0, 0
	event.sum = 0
	table.insert(facts, { what = "mood", mood = name, size = see.size })
end

function Event.new(row: Any, now: number, rng: Any, called: boolean?): Any
	local event = {
		row = row,
		rng = rng,
		help = {} :: { [number]: number },
		last = {} :: { [number]: number }, -- when somebody helped last
		given = {} :: { [number]: number },
		sum = 0,
		met = {} :: { [number]: number },
		step = 0,
		leftover = 0,
		see = {
			key = row.key,
			line = row.line,
			land = row.land,
			x = row.x,
			z = row.z,
			size = 3,
			phase = 1,
			lights = Config.LIGHTS,
			called = called == true,
			people = 1,
			spots = { false, false, false, false } :: { number | false },
			mood = "wake",
			at = now,
			till = now + Config.WAKE,
			pulled = 0,
			caught = 0,
		} :: Any,
		ends = now + Config.MOST - 4, -- the last second of each mood is a step late
		work = { 0, 0, 0, 0 },
		busy = {} :: { [number]: boolean }, -- where somebody scratched a moment ago
	}
	stand(event, now, row.x, row.z)
	return event
end

function Event.lonely(event: Any, now: number): boolean
	return event.see.mood == "itch" and next(event.help) == nil and now >= event.see.till - 1
end

function Event.wait(event: Any, seconds: number)
	event.see.till += seconds
	event.ends += seconds
end

function Event.helped(event: Any, user: number): boolean
	return (event.help[user] or 0) >= Config.HELPED
end

function Event.share(event: Any, user: number): number
	return min(1, (event.help[user] or 0) / Config.PAR)
end

local function help(event: Any, now: number, user: number, n: number)
	if n > 0 then
		event.help[user] = (event.help[user] or 0) + n
		event.last[user] = now
	end
end

-- Hands that work at once on a spot: more than half as many again as it wants get into each other's way.
local function hands(there: number, wants: number): number
	return min(there, wants * 1.5) / wants
end

-- The other one of two that want to be scratched at the same time. A called Hill has such a pair for whoever has a hill and a house to give:
-- eleven lights, one body she rides and one friend set down (design/wild/DAY14.md 6).
local function mate(event: Any, i: number): number?
	local pair = event.row.spots[i].pair
	if not pair and event.double then
		local kind = event.row.spots[i].size
		for k, other in event.row.spots do
			if
				other.kind == "light" and kind == 2
				or other.size == 2 and event.row.spots[i].kind == "light"
			then
				return k
			end
		end
	end
	return pair
end

local function itch(event: Any, facts: { Any }, now: number, dt: number, near: { Any })
	local see, row = event.see, event.row
	local open, most = 0, Event.count(see.people)
	for i, spot in row.spots do
		if see.spots[i] and see.spots[i] < 100 then
			open += 1
		end
		-- One alone cannot be eight Big: that spot only itches when there are enough hands or lights for it.
		if spot.kind == "light" and see.spots[i] == false then
			local lights = 0
			for _, p in near do
				lights += p.lights
			end
			event.can = lights >= Config.LIGHTS and see.people >= 5
		end
	end
	local left, busy = 0, {}
	-- Alone, but with a second friend: a pair itches at once for her, too. She sets one of them down at the other foot.
	local two = false
	for _, p in near do
		event.double = event.double
			or see.called and see.people < 5 and (p.team or 1) > 1 and (p.owns or 0) >= Config.DOUBLE
	end
	if see.people < 2 then
		for _, p in near do
			two = two
				or (p.team or 1) > 1
					and (event.active == 0 or now - (event.last[p.user] or -99) < Config.ACTIVE)
		end
	end
	for i, spot in row.spots do
		local now_ = see.spots[i]
		local other = mate(event, i)
		local pair = other and see.spots[other]
		local possible = spot.kind ~= "light" or event.can or event.double or now_ ~= false
		if now_ == false and possible then
			if open < most or (two or event.double) and pair and pair < 100 then
				see.spots[i], open = 0, open + 1
			end
			left += 1
		elseif now_ and now_ < 100 then
			left += 1
			local sx, sz = Event.world(row, spot.x, spot.z)
			local there, taps = 0, 0
			for _, p in near do
				if dist(p.x, p.z, sx, sz) <= spot.r then
					local worth = 0
					if spot.kind == "light" then
						worth = p.lights / Config.LIGHTS
					elseif p.size == spot.size and (spot.kind == "stay" or p.moved >= Config.RUN * dt) then
						worth = 1
					end
					if worth > 0 then
						there += worth
						taps += p.tap * worth
						help(event, now, p.user, dt * worth + p.tap * Config.TAP)
					end
				end
				-- Friends who were set down scratch where they stand.
				for _, pal in p.pals or {} do
					if dist(pal.x, pal.z, sx, sz) <= spot.r then
						local worth = if spot.kind == "light"
							then pal.lights / Config.LIGHTS
							elseif spot.kind == "stay" and pal.size == spot.size then 1
							else 0
						if worth > 0 then
							there += worth
							help(event, now, p.user, dt * worth)
						end
					end
				end
			end
			busy[i] = there > 0
			if there > 0 then
				local wants = if spot.kind == "light" then 1 else max(1, spot.share * see.people)
				-- Two that itch at the same time: scratch one, and the other is twice as bad.
				local both = not pair or pair >= 100 or see.people < 2 and not two or event.busy[other]
				event.work[i] += (dt * hands(there, wants) + taps * Config.TAP / wants) * (if both
					then 1
					else Config.APART)
				local done = min(100, floor(event.work[i] / (Config.SCRATCH[spot.kind] * event.times) * 100))
				see.spots[i] = done
				if done >= 100 then
					left -= 1
					table.insert(facts, { what = "scratched", spot = i })
				end
			end
		end
	end
	event.busy = busy
	if left == 0 or now >= see.till then
		mood(event, facts, now, "laugh", Config.LAUGH)
	end
end

local function pop(event: Any, facts: { Any }, now: number)
	local see, row = event.see, event.row
	see.size -= 1
	see.phase = 4 - see.size
	see.lights = if see.size == 2 then 3 elseif see.size == 1 then 1 else 0
	event.met, event.step, event.legs, event.leftover = {}, 0, 0, 0
	local x, z = Event.at(see.leg, now)
	table.insert(facts, { what = "pop", size = see.size, x = x, z = z })
	stand(event, now, x, z, 1.2)
	if see.size == 2 then
		mood(event, facts, now, "run", Config.STORM.time)
	elseif see.size == 1 then
		-- It joins the road where it is nearest.
		local best = math.huge
		for i, p in row.round do
			local d = dist(x, z, p[1], p[2])
			if d < best then
				best, event.step = d, i - 1
			end
		end
		mood(event, facts, now, "run", Config.GALLOP.time)
	else
		event.finds = Config.HIDE.finds[Event.crowd(see.people)]
		mood(event, facts, now, "hide", Config.HIDE.time)
	end
end

local function laugh(event: Any, facts: { Any }, now: number, near: { Any })
	local see = event.see
	local x, z = Event.at(see.leg, now)
	local reach = if see.size == 3 then Config.PULL_FROM else 110
	for _, p in near do
		if p.pull > 0 and dist(p.x, p.z, x, z) <= reach then
			event.sum += p.pull / (Config.PULL * max(1, Config.PULL_SHARE * see.people))
			help(event, now, p.user, p.pull * 1.5)
		end
	end
	see.pulled = min(100, floor(event.sum * 100 + 1e-6))
	if see.pulled >= 100 and now >= see.at + Config.LAUGH_LEAST or now >= see.till then
		pop(event, facts, now)
	end
end

local function storm(event: Any, facts: { Any }, now: number, near: { Any })
	local see, row, S = event.see, event.row, Config.STORM
	if now >= see.till then
		return mood(event, facts, now, "laugh", Config.LAUGH)
	elseif now < see.leg.till then
		return
	end
	local x, z = Event.at(see.leg, now)
	-- Whoever is as large as a house and stands where it wanted to hide: bump, and it sits down.
	local who = event.goal
	event.goal = nil
	if who then
		for _, p in near do
			if p.user == who and p.size >= 2 and dist(p.x, p.z, x, z) <= S.bump then
				event.met[p.user] = now
				event.sum += 1 / S.needs[Event.crowd(see.people)]
				help(event, now, p.user, 12)
				see.caught = min(100, floor(event.sum * 100 + 1e-6))
				table.insert(facts, { what = "bump", user = p.user })
				if see.caught >= 100 then
					return mood(event, facts, now, "laugh", Config.LAUGH)
				end
				return stand(event, now, x, z, S.sit)
			end
		end
	end
	local best, to = S.sees, nil :: Any
	local again, far = nil :: Any, S.sees -- the nearest of those it knows already
	for _, p in near do
		local d = dist(p.x, p.z, x, z)
		if p.size < 2 then
			continue -- nothing to hide behind
		elseif event.met[p.user] then
			if d < far then
				far, again = d, p
			end
		elseif d < best then
			best, to = d, p
		end
	end
	to = to or again -- not behind the same one twice as long as there are others
	if to then
		event.goal = to.user
		local d = max(1, dist(to.x, to.z, x, z))
		local stop = min(d, 15) -- before her feet
		return go(event, now, to.x + (x - to.x) / d * stop, to.z + (z - to.z) / d * stop, S.speed)
	end
	event.step = event.step % #row.storm + 1
	event.legs = (event.legs or 0) + 1
	local p = if event.gate and event.legs % 2 == 1
		then { event.gate.x, event.gate.z } -- somebody has blown the great horn for it
		else row.storm[event.step]
	return go(event, now, p[1], p[2], S.speed)
end

local function gallop(event: Any, facts: { Any }, now: number, dt: number, near: { Any })
	local see, row, G = event.see, event.row, Config.GALLOP
	local x, z = Event.at(see.leg, now)
	local beside = 0
	for _, p in near do
		if p.size == 1 and p.moved >= Config.RUN * dt and dist(p.x, p.z, x, z) <= G.reach then
			beside += 1
			help(event, now, p.user, dt * 1.5)
		end
	end
	if beside > 0 then
		local wants = max(1, 0.2 * see.people)
		event.sum += dt * hands(beside, wants)
		see.caught = min(100, floor(event.sum / G.ride * 100))
	end
	if see.caught >= 100 or now >= see.till then
		if see.caught >= 100 then
			table.insert(facts, { what = "ridden" })
		end
		stand(event, now, x, z)
		return mood(event, facts, now, "laugh", Config.LAUGH)
	elseif now >= see.leg.till then
		event.step = event.step % #row.round + 1
		event.legs = (event.legs or 0) + 1
		local p = if event.gate and event.legs % 6 == 1
			then { event.gate.x, event.gate.z }
			else row.round[event.step]
		-- Every now and then it listens whether there was thunder.
		go(event, now, p[1], p[2], if event.legs % G.every == 0 then G.slow else G.speed)
	end
end

local function feast(event: Any, facts: { Any }, now: number)
	mood(event, facts, now, "feast", Config.FEAST)
end

local function hide(event: Any, facts: { Any }, now: number, dt: number, near: { Any })
	local see, row, H = event.see, event.row, Config.HIDE
	-- Whoever rushes about in the grass looking for it helps already, found or not.
	for _, p in near do
		if p.size <= 1 and p.moved >= Config.RUN * dt then
			local x, z = Event.at(see.leg, now)
			if dist(p.x, p.z, x, z) <= H.seek then
				help(event, now, p.user, dt * 0.5)
			end
		end
	end
	if event.step == 0 or event.jump then
		if now < see.leg.till then
			return
		end
		local x, z = Event.at(see.leg, now)
		local to = event.rng:Int(1, #row.hides)
		if to == event.step then
			to = to % #row.hides + 1
		end
		event.step, event.jump = to, false
		-- Far away it must get there before the ones who follow, or the grass is a long way off.
		local p = row.hides[to]
		return go(event, now, p[1], p[2], max(H.speed, dist(x, z, p[1], p[2]) / 6))
	elseif now < see.leg.till then
		return
	end
	local x, z = Event.at(see.leg, now)
	for _, p in near do
		if p.size <= 1 and dist(p.x, p.z, x, z) <= H.reach then
			event.sum += 1
			see.caught = min(100, floor(event.sum / event.finds * 100))
			help(event, now, p.user, 12)
			table.insert(facts, { what = "found", user = p.user })
			if event.sum >= event.finds then
				return feast(event, facts, now)
			end
			event.jump = true
			return
		end
	end
	if now >= see.till then
		feast(event, facts, now) -- it comes out by itself: it is lonely in there
	end
end

local function giving(event: Any, facts: { Any }, now: number, near: { Any })
	local see = event.see
	local x, z = Event.at(see.leg, now)
	local all, gave = 0, 0
	for _, p in near do
		-- Who only comes to the feast holds as well, and with that has helped.
		if p.pull > 0 and dist(p.x, p.z, x, z) <= 150 and (event.help[p.user] or 0) < Config.HELPED then
			help(event, now, p.user, p.pull * 2.5)
		end
		if Event.helped(event, p.user) then
			all += 1
			local was = event.given[p.user] or 0
			if p.pull > 0 and was < Config.GIVE and dist(p.x, p.z, x, z) <= 150 then
				event.given[p.user] = was + p.pull
				if was + p.pull >= Config.GIVE then
					table.insert(facts, { what = "given", user = p.user })
				end
			end
			if (event.given[p.user] or 0) >= Config.GIVE then
				gave += 1
			end
		end
	end
	see.pulled = if all > 0 then floor(gave / all * 100) else 0
	if now >= see.till or (now >= see.at + Config.FEAST_LEAST and see.pulled >= 100) then
		local fx, fz = Event.at(see.leg, now)
		mood(event, facts, now, "home", Config.HOME)
		see.leg = {
			x0 = fx,
			z0 = fz,
			x1 = event.row.x,
			z1 = event.row.z,
			at = now + 1,
			till = now + Config.HOME - 2,
		}
	end
end

local function home(event: Any, facts: { Any }, now: number)
	local see = event.see
	local t = (now - see.at) / Config.HOME
	local size = if t < 0.15 then 0 elseif t < 0.4 then 1 elseif t < 0.8 then 2 else 3
	if size ~= see.size then
		see.size, see.phase = size, 4 - size
		see.lights = if size == 3 then Config.LIGHTS elseif size == 2 then 3 else size
		table.insert(facts, { what = "grow", size = size })
	end
	if now >= see.till then
		see.size, see.phase, see.lights = 3, 1, Config.LIGHTS
		table.insert(facts, { what = "over" })
		event.over = true
	end
end

function Event.step(event: Any, now: number, dt: number, people: { Any }): { Any }
	local see, facts = event.see, {}
	if event.over then
		return facts
	end
	local x, z = Event.at(see.leg, now)
	local near, active = {}, 0
	for _, p in people do
		-- Who has just helped is still there when he takes a run-up.
		local busy = now - (event.last[p.user] or -99) < Config.ACTIVE
		if busy or dist(p.x, p.z, x, z) <= Config.NEAR then
			table.insert(near, p)
			active += if busy then 1 else 0
		end
	end
	event.active = active
	see.people = max(1, active)
	event.times = if see.called then Config.CALLED.times else 1
	if see.mood == "wake" then
		if now >= see.till then
			mood(event, facts, now, "itch", Config.ITCH)
		end
	elseif see.mood == "itch" then
		itch(event, facts, now, dt, near)
	elseif see.mood == "laugh" then
		laugh(event, facts, now, near)
	elseif see.mood == "run" then
		if see.size == 2 then
			storm(event, facts, now, near)
		else
			gallop(event, facts, now, dt, near)
		end
	elseif see.mood == "hide" then
		hide(event, facts, now, dt, near)
	elseif see.mood == "feast" then
		giving(event, facts, now, near)
	elseif see.mood == "home" then
		home(event, facts, now)
	end
	-- Nobody came at all: it scratches itself once and lies down again.
	if see.mood == "laugh" and see.size == 3 and next(event.help) == nil then
		event.over = true
		table.insert(facts, { what = "over", alone = true })
	end
	return facts
end

-- Which Hill the gong with this number (counted since 1970) wakes: all servers the same one. Never one land twice in a row, and whoever
-- plays an hour every evening at the same time has met all nine after a week at the latest: a day is no whole number of rounds (clock.spec).
local lands: { [Any]: { { Any } } } = {}
-- fresh(row) -> n: for how many of those who are here it would be the first time. When that is a third of them or more (of = all), the one
-- that is new to most comes instead of the one whose turn it is: on her second evening it is another Hill than yesterday.
function Event.choose(rows: { Any }, index: number, of: number, fresh: (Any) -> number): Any
	local best = Event.pick(rows, index)
	local most = fresh(best)
	for _, row in rows do
		local n = fresh(row)
		if n > most and n * 3 >= of then
			best, most = row, n
		end
	end
	return best
end

function Event.pick(rows: { Any }, index: number): Any
	local list = lands[rows]
	if not list then
		list = {}
		local at = {}
		for _, row in rows do
			if not at[row.land] then
				at[row.land] = {}
				table.insert(list, at[row.land])
			end
			table.insert(at[row.land], row)
		end
		lands[rows] = list
	end
	local hills = list[index % #list + 1]
	return hills[index // #list % #hills + 1]
end

return Event
