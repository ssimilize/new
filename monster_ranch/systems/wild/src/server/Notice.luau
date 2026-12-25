--!native
--[[
	Notice: how wild ones take a player, by the two sizes (design/wild/lanes/wild.md). A member that has noticed somebody carries
	`notice` = { kind, p, at, till, ... }; Life asks Step for as long as it says true.

	  gap = size of the player minus its own
	    look     it stops chewing and looks                          any gap, first of all
	    sniff    comes near, nose to nose, then it wants to play     gap 0, both small or horses
	    race     gallops beside you along your way                   gap -1 to 1, you gallop, it is a horse or more
	    lean     walks up and leans on you                           gap 0, houses and hills
	    scatter  small ones run from what is much bigger, stop, and look back      gap 2 and more
	    baby     but some take you for their mother and trot after you             gap 2 and more
	    bend     looks down at you, lies down so that you can see its face         gap -1 and less
	    nudge    somebody smaller has leant on it for a second: head round, there is a face; it sleeps or chews on afterwards     houses, hills
	    creep    walks up behind you, hides its face when you turn round           Boolet
	    bow      chest down, rump up: play with me                   after all kind ones; that is how a fight begins
	    stay     nothing to ask, or no answer: it keeps her company        whoever came by itself (sniff, creep, come), one at a time
	    follow   it was asked for (hiccups, lost babies ...): stays behind you

	  A player says the most by being still: whoever stands or walks is come to, whoever gallops is raced or made way for.
	  Only so many want something of one player at the same time (MOST), and one that got no answer finds him boring for a while.
]]

local sin, cos, sqrt, min, max = math.sin, math.cos, math.sqrt, math.min, math.max

local Aloft = require(script.Parent.Aloft)
local Config = require(game:GetService("ReplicatedStorage").Systems.Wild.Config)

local Notice = {}

local MOST = 3 -- of one herd
local CALM, GALLOP = 9, 26 -- studs a second, of the player's own size (see pace)
local STAYS, LOOKED, LONGEST = 40, 3, 90 -- who came to her by itself stays at least so long and until she has looked at it so long; never longer
local NUDGE, AGAIN = 0.9, 14 -- seconds somebody leans on a large one until it looks round; so long it then lets it be
local AS = { 0.4, 1, 0.75, 0.8 } -- what is quick for a horse is quicker for a kitten

local Life: any

function Notice.Attach(life)
	Life = life
end

local function away(m, p): number
	return sqrt((p.x - m.x) ^ 2 + (p.z - m.z) ^ 2)
end

local function pace(p): number
	return p.speed / AS[p.size + 1]
end

local function begin(m, kind: string, p, now: number, seconds: number, more: any?)
	local notice = more or {}
	notice.kind, notice.p, notice.at, notice.till = kind, p, now, now + seconds
	if m.pair then
		m.herd.life:Alone(m)
	end
	Life.Halt(m)
	m.face = nil
	m.notice = notice
end
Notice.Begin = begin

-- Is she right up against one that is larger than she, and has been for a moment? It may sleep, chew or stand with its back to her: nobody
-- walks against a green wall and does not learn that it is a monster (land, 24 Dec 2026).
local function nudged(m, p, now: number): boolean
	if m.size < 2 or p.size >= m.size or m.herd.still or m.perch then
		return false
	end
	if away(m, p) > 0.45 * m.studs + 0.3 * p.studs + 1 then
		if m.leans and m.leans.user == p.user then
			m.leans = nil
		end
		return false
	elseif not m.leans or m.leans.user ~= p.user then
		m.leans = { user = p.user, since = now }
	end
	if now - m.leans.since < NUDGE or now < (m.felt or 0) then
		return false
	end
	m.felt = now + AGAIN
	begin(m, "nudge", p, now, 7, { slept = m.herd.asleep })
	return true
end

-- Does the herd's member care about this player now?
local function meet(life, h, m, p, now: number): boolean
	local far = away(m, p)
	local gap = p.size - m.size
	local reach = (16 + 1.8 * m.studs + 0.9 * p.studs) * p.unseen
	if far > reach * 1.7 or now < (m.bored[p.user] or 0) or not Aloft.Near(m, far, p) then
		return false
	end
	local rng, habit = life.rng, m.habit
	local fast = pace(p) > GALLOP
	local calm = pace(p) < CALM
	if h.asleep then
		-- Only something very large that comes very near wakes somebody up.
		if p.size == 3 and far < 0.7 * p.studs and gap >= 2 and p.speed > 4 then
			m.bored[p.user] = now + 40
			begin(m, "look", p, now, 4, { act = "surprised" })
			return true
		end
		return false
	end
	if p.size == 0 and gap < 0 and not fast then
		-- Nobody hears a kitten behind its back: that is how one says boo (tasks, shared/Boo has the same angle).
		local front = -sin(m.r) * (p.x - m.x) - cos(m.r) * (p.z - m.z)
		if front < 0.35 * far then
			return false
		end
	end
	if gap >= 2 then
		if far > reach then
			return false
		end
		if m.luck < 0.24 + 0.25 * habit.bold and m.size == 0 then
			begin(m, "baby", p, now, 16 + rng:Next() * 10)
		else
			local run = max(24, p.studs * 0.9) * (1.3 - 0.6 * habit.bold)
			local a = Life.To(p.x, p.z, m.x, m.z) + (rng:Next() - 0.5) * 1.2
			begin(m, "scatter", p, now, 9, { x = m.x - sin(a) * run, z = m.z - cos(a) * run })
		end
		return true
	end
	if fast then
		if gap >= -1 and gap <= 1 and m.size >= 1 and p.size >= 1 and far < reach * 1.5 then
			if rng:Next() < 0.25 + 0.6 * habit.play then
				local side = if rng:Next() < 0.5 then -1 else 1
				begin(
					m,
					"race",
					p,
					now,
					6 + rng:Next() * 5,
					{ side = side * (0.8 + rng:Next() * 0.6), lane = rng:Next() }
				)
				return true
			end
			m.bored[p.user] = now + 8
		elseif gap > 0 and far < 0.8 * p.studs then
			-- out of the way
			local a = Life.To(p.x, p.z, m.x, m.z)
			begin(m, "scatter", p, now, 5, { x = m.x - sin(a) * 12, z = m.z - cos(a) * 12 })
			return true
		end
		return false
	end
	if far > reach then
		return false
	end
	if h.scene and rng:Next() < 0.7 then
		return false -- they are busy with something better
	end
	if gap == 0 and m.size >= 2 then
		begin(m, "lean", p, now, 16)
	elseif habit.scene == "creep" and calm then
		begin(m, "creep", p, now, 90)
	elseif gap < 0 then
		begin(m, "bend", p, now, 9)
	elseif calm and rng:Next() < 0.35 + 0.5 * habit.bold then
		begin(m, "sniff", p, now, 14)
	else
		begin(
			m,
			"look",
			p,
			now,
			2.5 + rng:Next() * 2,
			{ act = if rng:Next() < habit.bold then "look" else "peek" }
		)
	end
	return true
end

function Notice.Herd(life, h, players, now: number)
	for _, p in players do
		if
			p.busy
			or h.guest and p.waits and p.waits[h.line]
			or (p.x - h.x) ^ 2 + (p.z - h.z) ^ 2 > (h.r + 60 + p.studs + 2 * h.unit) ^ 2
		then
			continue
		end
		local busy = 0
		for _, m in h.list do
			if m.notice and m.notice.p.user == p.user then
				busy += 1
			end
		end
		local most = if p.size >= 2 or pace(p) > GALLOP then 9 else MOST
		for _, m in h.list do
			if busy >= most then
				break
			end
			if
				not m.held
				and not m.way
				and now >= (m.told or 0)
				and not m.notice
				and not (m.only and m.only ~= p.user)
			then
				if nudged(m, p, now) or meet(life, h, m, p, now) then
					busy += 1
				end
			end
		end
	end
end

-- It has had enough of this player for a while.
local function bore(m, p, now: number, seconds: number)
	m.bored[p.user] = now + seconds * (0.8 + 0.4 * m.luck)
	return false
end

-- Play with me! One at a time asks one player. Whoever is new is asked by kittens only; the others look, and go on eating.
local function ask(life, m, p, now: number): boolean
	if m.size > 0 and p.pool and p.pool < Config.ASKS then
		return bore(m, p, now, 30)
	end
	if (p.asked or 0) > now or life.rng:Next() > 0.25 + 0.75 * m.habit.play or m.size > 2 and p.size == 0 then
		return bore(m, p, now, 30)
	end
	p.asked = now + 13
	begin(m, "bow", p, now, 12)
	return true
end

-- Whoever came to her by itself does not turn round at once when there is nothing to ask, or no answer: a player saw a golden one as
-- tall as a horse come, look at her and be gone after nine seconds, and never knew what it wanted (Studio, 25 Dec 2026). One at a time.
local function stay(m, p, now: number): boolean
	local other = p.company
	local with = other and other ~= m and other.notice
	if with and with.kind == "stay" and with.p.user == p.user or now > (m.came or -1e9) + LONGEST then
		return false
	end
	p.company = m
	begin(m, "stay", p, now, LONGEST)
	return true
end

local function greet(life, m, p, now: number): boolean
	m.came = now
	return ask(life, m, p, now) or stay(m, p, now)
end

-- Does the player look at it?
local function seen(m, p, far: number): boolean
	return (-sin(p.r) * (m.x - p.x) - cos(p.r) * (m.z - p.z)) / max(0.1, far) > 0.25
end

local steps: { [string]: (any, any, any, any, number, number) -> boolean } = {}

function steps.look(_life, m, n, p, now, dt)
	m.v = 0
	if Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt) then
		Life.Say(m, n.act or "look")
	end
	return now < n.till or bore(m, p, now, 22)
end

function steps.sniff(life, m, n, p, now, dt)
	local far = away(m, p)
	local touch = 0.6 * (m.studs + p.studs)
	if n.met then
		m.v = 0
		Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt)
		if now < n.met + 2.6 then
			Life.Say(m, "boop")
			return far < touch * 3 or bore(m, p, now, 25)
		end
		return greet(life, m, p, now)
	elseif pace(p) > GALLOP or far > touch * 9 or now > n.till then
		return bore(m, p, now, 20)
	elseif far < touch * 1.15 then
		n.met = now
		return true
	end
	-- Not straight: a few steps, a stop, one looks whether it is all right.
	local stop = (now - n.at) % 2.6 > 1.9 - m.habit.bold
	if stop and far > touch * 1.8 then
		m.v = 0
		Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt)
		Life.Say(m, "look")
	else
		m.tx, m.tz, m.speed = p.x, p.z, Life.Walks(m) * 1.4
		life:Move(m, dt)
	end
	return true
end

function steps.race(life, m, n, p, now, dt)
	if now > n.till or p.speed < 14 then
		-- Done: it is out of breath and proud, or wants more.
		if not n.done then
			n.done = now
			Life.Halt(m)
		end
		m.v = max(0, m.v - dt * 40)
		Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt)
		Life.Say(m, if now < n.done + 2.2 then "cheer" else "look")
		if now > n.done + 3 then
			return if p.speed < 14 then ask(life, m, p, now) else bore(m, p, now, 25)
		end
		return true
	end
	-- Beside you, half a body ahead: it wants to be seen.
	local dx, dz = p.vx / p.speed, p.vz / p.speed
	local out = n.side * 0.75 * (m.studs + p.studs)
	local ahead = m.studs * (0.4 + 1.6 * n.lane + 0.7 * sin(now * 1.3 + m.id))
	m.tx = p.x + dx * (ahead + p.speed * 0.35) - dz * out
	m.tz = p.z + dz * (ahead + p.speed * 0.35) + dx * out
	local far = sqrt((m.tx - m.x) ^ 2 + (m.tz - m.z) ^ 2)
	m.speed = min(life.RACE[m.size + 1], p.speed + (far - p.speed * 0.35) * 1.5 + 4)
	m.speed = max(m.speed, Life.Runs(m))
	life:Move(m, dt, life.RUNS)
	if far > 90 then
		n.till = now -- left behind
	end
	return true
end

function steps.lean(life, m, n, p, now, dt)
	if p.size ~= m.size or away(m, p) > 5 * m.studs or now > n.till then
		return bore(m, p, now, 35)
	end
	-- To the side it is already on.
	local rx, rz = cos(p.r), -sin(p.r)
	local side = if (m.x - p.x) * rx + (m.z - p.z) * rz > 0 then 1 else -1
	n.side = n.side or side
	m.tx, m.tz = p.x + rx * n.side * 0.62 * m.studs, p.z + rz * n.side * 0.62 * m.studs
	m.speed = max(Life.Walks(m) * 1.5, p.speed)
	if not n.met or p.speed > 6 then
		n.met = life:Move(m, dt)
		return true
	end
	m.v = 0
	if Life.Turn(m, p.r, dt) then
		n.since = n.since or now
		Life.Say(m, if now < n.since + 5 then "giggle" else "sit")
		if now > n.since + 8 then
			return ask(life, m, p, now)
		end
	end
	return true
end

function steps.scatter(life, m, n, p, now, dt)
	if not n.there then
		m.tx, m.tz, m.speed = n.x, n.z, life.RACE[m.size + 1]
		n.there = life:Move(m, dt, life.FLEES) and now or nil
		return now < n.till or bore(m, p, now, 14)
	end
	m.v = 0
	-- Safe. And curious again at once.
	Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt)
	Life.Say(m, if now < n.there + 1.2 then "surprised" else "peek")
	return now < n.there + 4 or bore(m, p, now, 12 + 14 * (1 - m.habit.bold))
end

function steps.baby(life, m, n, p, now, dt)
	if n.kind == "follow" then
		if now > n.till then
			return false
		end
	elseif p.size - m.size < 2 or now > n.till then
		return if p.size == m.size then ask(life, m, p, now) else bore(m, p, now, 45)
	end
	local far = away(m, p)
	local keep = 0.75 * p.studs + 2 + 3 * m.luck
	if far > keep * 1.25 then
		local a = m.id * 2.4
		m.tx, m.tz = p.x + sin(p.r + a * 0.15) * keep, p.z + cos(p.r + a * 0.15) * keep
		m.speed = min(life.RACE[1] * 1.6, 6 + (far - keep) * 1.4)
		life:Move(m, dt, life.RUNS)
	else
		m.v = 0
		Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt)
		Life.Say(m, if (now + m.luck * 5) % 5 < 2.4 then "awe" else "boing")
	end
	return true
end
steps.follow = steps.baby

function steps.bend(life, m, n, p, now, dt)
	local far = away(m, p)
	if now > n.till or far > 4 * m.studs + 12 then
		return if far < 2 * m.studs + 8 then ask(life, m, p, now) else bore(m, p, now, 25)
	end
	m.v = 0
	if Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt) then
		local since = now - n.at
		Life.Say(
			m,
			if since < 3 then "tilt" elseif m.size >= 2 then "lie" elseif since < 6 then "look" else "boop"
		)
	end
	return true
end

function steps.nudge(life, m, n, p, now, dt)
	local far, since = away(m, p), now - n.at
	if now > n.till or far > 2 * m.studs + 10 then
		return if n.slept or far > 2 * m.studs + 8 then bore(m, p, now, 20) else ask(life, m, p, now)
	end
	m.v = 0
	local there = Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt)
	-- The head first, the rest of it follows; then down to her, so that she sees the face.
	Life.Say(m, if since < 0.7 then "peek" elseif not there or since < 3 then "tilt" else "lie")
	return true
end

-- It wants to be found: whoever looks at it for LOOKED seconds has caught it, and so has whoever comes close, seen or not. Then it laughs.
function steps.creep(life, m, n, p, now, dt)
	local far = away(m, p)
	if far > 90 or now > n.till then
		return bore(m, p, now, 20)
	end
	local looks = seen(m, p, far)
	local touch = 0.6 * (m.studs + p.studs)
	if looks and far < 4 * touch + 20 then
		n.looked = (n.looked or 0) + dt
	end
	if n.met or far <= touch * 1.2 or (n.looked or 0) >= LOOKED then
		n.met = n.met or now
		m.v = 0
		Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt)
		Life.Say(m, "cheer") -- boo!
		if now > n.met + 2 then
			return greet(life, m, p, now)
		end
	elseif looks then
		m.v = 0
		Life.Say(m, "shy")
	else
		m.tx, m.tz, m.speed = p.x, p.z, Life.Walks(m) * 1.6
		life:Move(m, dt, life.CREEPS)
	end
	return true
end

-- Company: it stands beside her and looks at her; when she comes close it is glad, and asks her once more.
function steps.stay(life, m, n, p, now, dt)
	local far = away(m, p)
	local touch = 0.6 * (m.studs + p.studs)
	if seen(m, p, far) then
		n.looked = (n.looked or 0) + dt
	end
	local since = now - m.came
	if far > 60 + 2 * m.studs or since > LONGEST or since > STAYS and (n.looked or 0) >= LOOKED then
		return bore(m, p, now, 45)
	end
	m.v = 0
	Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt)
	if far > touch * 1.6 then
		n.apart, n.near = true, nil
	elseif not n.near then
		n.near = now
	end
	if n.near and now < n.near + 3 then
		Life.Say(m, if n.apart then "happy" else "giggle")
	elseif n.near and n.apart and not n.again then
		n.again = true
		ask(life, m, p, now)
	else
		Life.Say(m, if (now - n.at) % 7 < 2.5 then "wave" else "look")
	end
	return true
end

-- In her first great weather: it runs to her, and asks at once.
function steps.come(life, m, n, p, now, dt)
	if now > n.till or p.busy then
		return bore(m, p, now, 40)
	elseif away(m, p) > 0.9 * (m.studs + p.studs) + 3 then
		m.tx, m.tz, m.speed = p.x, p.z, max(Life.Runs(m), min(life.RACE[m.size + 1], away(m, p) / 6))
		life:Move(m, dt, life.RUNS)
		return true
	end
	p.asked, m.came = now + 22, now
	begin(m, "bow", p, now, 20)
	return true
end

function steps.bow(_life, m, n, p, now, dt)
	local far = away(m, p)
	m.v = 0
	Life.Turn(m, Life.To(m.x, m.z, p.x, p.z), dt)
	if now > n.till or far > 60 + 2 * m.studs then
		Life.Say(m, "sit")
		n.over = n.over or now
		return now < n.over + 1.5 or far <= 60 + 2 * m.studs and stay(m, p, now) or bore(m, p, now, 40)
	end
	Life.Say(m, "bow")
	return true
end

function Notice.Step(life, m, now: number, dt: number): boolean
	local n = m.notice
	local p = n.p
	if p.gone then
		return false
	end
	return steps[n.kind](life, m, n, p, now, dt)
end

return Notice
