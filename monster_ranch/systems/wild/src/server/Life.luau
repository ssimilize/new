--!native
--[[
	Life: the brain and the legs of all wild monsters, as numbers. Knows no Roblox and no other system: what it needs comes in `env`.

		Life.new(env) -> life      env = { rng, Height(x, z), Good(x, z, land) -> boolean, Blocks(x, z, reach) -> { { x, z, r } } }
		life:Herd({ line, stuff, land, x, z, r, from, till }) -> herd            life:Add(herd, size, { x?, z?, ... }) -> member
		life:Drop(member)          life:Get(id)
		life:Step(now, hour, players, part, parts)     one part of the herds, 10 times a second each
			players = { { user, player, x, z, vx, vz, speed, size, studs, unseen, still } }

	A member: id, line, stuff, coat, size, x, z, r (0 = north, turning left), v (studs a second), act (Herd.CODE), tell (so many more
	packets must carry it), herd, held = why | false. What it does comes from the first of these that has something to say:
	    held  a fight or somebody's hands       notice  a player (Notice)       pair  another one: tag, greeting, following
	    trip  the herd goes somewhere           scene   the herd's own thing (Scenes)      sleep, or whatever it feels like

	A herd with nobody within WAKE studs costs nothing: it is put where it belongs by the hour when somebody comes near.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Wild = ReplicatedStorage.Systems.Wild
local Content = game:GetService("ReplicatedStorage").Content
local Lands, Lines = require(Content.Lands), require(Content.Lines)
local Herd = require(Wild.Herd)
local Habits = require(Wild.Habits)
local Config = require(Wild.Config)
local Aloft = require(script.Parent.Aloft)
local Notice = require(script.Parent.Notice)
local Scenes = require(script.Parent.Scenes)

local CODE, ACTS = Herd.CODE, Herd.ACTS
local sin, cos, sqrt, min, max, abs, floor, atan2, pi =
	math.sin, math.cos, math.sqrt, math.min, math.max, math.abs, math.floor, math.atan2, math.pi
local TAU = 2 * pi
local STAND, WALK, RUN, CREEP, FLEE = CODE.stand, CODE.walk, CODE.run, CODE.creep, CODE.flee

local Life = { Notice = Notice, RACE = Config.RACE, RUNS = RUN, CREEPS = CREEP, FLEES = FLEE }
Life.__index = Life
Notice.Attach(Life)
Aloft.Attach(Life)

-- Everyday acts: seconds at least and at most.
local LONG: { [string]: { number } } = {
	stand = { 1.5, 4 },
	graze = { 5, 11 },
	drink = { 4, 8 },
	sit = { 6, 14 },
	lie = { 9, 20 },
	doze = { 12, 26 },
	curl = { 8, 18 },
	look = { 2, 4 },
	dance = { 4, 7 },
	shove = { 3, 5 },
	trick1 = { 6, 7 },
	roll = { 3, 5 },
	awe = { 3, 6 },
}
local OTHER = { 2.6, 3.4 }
local HIGH = { boing = true, hop = true, cheer = true, spin = true, dance = true } -- not for the big ones: the ground would answer
local TWO = { tag = true, greet = true, follow = true }

-- The likes of a family as a list one can draw from.
local draws: { [string]: any } = {}
local function draw(line: string): any
	local found = draws[line]
	if not found then
		found = { names = {}, weights = {} }
		for name in Habits[line].day do
			table.insert(found.names, name)
		end
		table.sort(found.names)
		for i, name in found.names do
			assert(name == "wander" or TWO[name] or CODE[name], "Habits: no such act: " .. name)
			found.weights[i] = Habits[line].day[name]
		end
		draws[line] = found
	end
	return found
end

function Life.new(env)
	return setmetatable({
		env = env,
		rng = env.rng,
		herds = {},
		byId = {},
		count = 0,
		last = 0,
		now = 0,
		players = {},
	}, Life)
end

function Life:Get(id: number): any
	return self.byId[id]
end

-- ─── Coming and going ────────────────────────────────────────────────────────────────

function Life:Herd(row): any
	local habit = Habits[row.line]
	local herd = {
		line = row.line,
		stuff = row.stuff,
		land = row.land,
		homeX = row.x,
		homeZ = row.z,
		x = row.x,
		z = row.z,
		r = row.r,
		from = row.from or 0,
		till = row.till or 24,
		life = self,
		habit = habit,
		list = {},
		awake = false,
		asleep = false,
		scene = nil :: any,
		trip = nil :: any,
		sceneAt = 0,
		tripAt = 0,
		driftAt = 0,
		last = 0,
		unit = 1,
		seen = 0,
		spread = row.r,
		blocks = {},
		blockX = row.x,
		blockZ = row.z,
		want = row.n,
		guest = row.guest or false, -- the day it came: a family that visits this land (content/Calendar)
		leaves = false, -- its week is over: who goes is not made up for
		own = row.own == true, -- a single one that somebody leads: where it is, there is its home
		still = row.still, -- it lies there and faces so (radians): grass grows on it
		alone = row.alone == true, -- one that came for its own reasons: no scenes, no trips
	}
	table.insert(self.herds, herd)
	return herd
end

-- Who takes part in what the herd does, the largest first; those as tall as a hill only watch.
local function sort(herd)
	local chorus = {}
	local small = 9
	for _, m in herd.list do
		small = min(small, m.size)
	end
	local sum = 0
	for _, m in herd.list do
		if m.size <= 1 or m.size == small then
			table.insert(chorus, m)
		end
	end
	table.sort(chorus, function(a, b)
		if a.size == b.size then
			return a.id < b.id
		end
		return a.size > b.size
	end)
	for i, m in chorus do
		m.part = i - 1
		sum += m.studs
	end
	herd.chorus = chorus
	local large = 0
	for _, m in herd.list do
		large = max(large, m.size)
	end
	herd.seen = Config.SEEN[large + 1]
	herd.unit = if #chorus > 0 then sum / #chorus * 1.15 else 8
end

function Life:Add(herd, size: number, more: any?): any
	more = more or {}
	assert(self.count < Config.CEILING, "Wild: too many")
	local id = self.last
	repeat
		id = id % 65535 + 1
	until not self.byId[id]
	self.last = id
	local rng = self.rng
	local a, far = rng:Next() * TAU, sqrt(rng:Next()) * herd.r
	local m = {
		id = id,
		key = "w_" .. id,
		line = more.line or herd.line,
		stuff = more.stuff or herd.stuff,
		coat = more.coat or false,
		way = more.way or false,
		only = more.only or false,
		size = size,
		natural = size,
		studs = Herd.studs(id, size),
		x = more.x or herd.x + sin(a) * far,
		z = more.z or herd.z + cos(a) * far,
		r = more.r or rng:Next() * TAU,
		v = 0,
		act = STAND,
		tell = 3,
		till = 0,
		herd = herd,
		habit = Habits[more.line or herd.line],
		held = false,
		bored = {}, -- [user] = until when a player is nothing new
		dies = more.dies or false,
		part = 0,
		luck = rng:Next(),
	}
	self.byId[id] = m
	self.count += 1
	table.insert(herd.list, m)
	sort(herd)
	return m
end

function Life:Drop(m)
	if self.byId[m.id] ~= m then
		return
	end
	self.byId[m.id] = nil
	self.count -= 1
	m.gone = true
	local herd = m.herd
	table.remove(herd.list, table.find(herd.list, m))
	self:Alone(m)
	Aloft.Off(m)
	if #herd.list == 0 and (herd.alone or herd.leaves) then
		table.remove(self.herds, table.find(self.herds, herd))
	else
		sort(herd)
	end
end

-- It is another size now (somebody took lights out of it or put them back).
function Life:Size(m, size: number)
	if m.size ~= size then
		m.size = size
		m.studs = Herd.studs(m.id, size)
		m.tell = 4
		sort(m.herd)
	end
end

-- ─── Words for the legs ──────────────────────────────────────────────────────────────

local function say(m, name: string)
	local code = CODE[name]
	if m.act ~= code then
		m.act = code
		m.tell = 3
	end
end
Life.Say = say

-- Goes there; then does `act` looking `face`.
local function go(m, x: number, z: number, speed: number, act: string?, face: number?, long: number?)
	m.tx, m.tz, m.speed, m.after, m.face, m.long = x, z, speed, act or "stand", face, long
end
Life.Go = go

local function halt(m)
	m.tx, m.tz = nil, nil
end
Life.Halt = halt

function Life.Walks(m): number
	return Config.WALK[m.size + 1] * m.habit.pace
end
function Life.Runs(m): number
	return Config.RUN[m.size + 1] * (0.6 + 0.4 * m.habit.pace)
end
local walks, runs = Life.Walks, Life.Runs

local function wrap(a: number): number
	return (a + pi) % TAU - pi
end

local function to(x: number, z: number, tx: number, tz: number): number
	return atan2(-(tx - x), -(tz - z))
end
Life.To = to

-- Turns on the spot; true when it looks there.
local function turn(m, face: number, dt: number): boolean
	local diff = wrap(face - m.r)
	if abs(diff) < 0.04 then
		return true
	end
	local most = Config.TURN[m.size + 1] * dt
	m.r += max(-most, min(most, diff))
	m.tell = max(m.tell, 1)
	return abs(diff) <= most
end
Life.Turn = turn

-- One step on the way; true when it is there. what = the word for the legs (else by its speed).
function Life:Move(m, dt: number, what: number?): boolean
	local dx, dz = m.tx - m.x, m.tz - m.z
	local far = sqrt(dx * dx + dz * dz)
	local near = 0.12 * m.studs + 0.1
	if far <= near then
		m.v = 0
		return true
	end
	local diff = wrap(atan2(-dx, -dz) - m.r)
	local speed = m.speed
	local most = Config.TURN[m.size + 1] * (1 + speed / (Config.RUN[m.size + 1] * 1.5)) * dt
	m.r += max(-most, min(most, diff))
	local want = speed * max(0.12, min(1, cos(diff) * 1.5 - 0.2))
	want = min(want, far * 3 + 0.4 * m.studs)
	m.v += (want - m.v) * min(1, dt * (if want > m.v then 4 else 7))
	local step = min(m.v * dt, far)
	-- Along its nose; near the goal straight to it, so that it arrives instead of circling.
	local blend = max(0, min(1, 1.3 - far / (1.6 * m.studs)))
	local nx, nz = -sin(m.r) * (1 - blend) + dx / far * blend, -cos(m.r) * (1 - blend) + dz / far * blend
	local x, z = m.x + nx * step, m.z + nz * step
	for _, block in m.herd.blocks do
		local bx, bz = x - block.x, z - block.z
		local room = block.r + 0.4 * m.studs
		local d2 = bx * bx + bz * bz
		if d2 < room * room and d2 > 1e-4 then
			-- Around it: out to its edge, and a little to the side it is already on.
			local d = sqrt(d2)
			x, z = block.x + bx / d * room, block.z + bz / d * room
			local side = if bx * nz - bz * nx > 0 then 1 else -1
			x, z = x - bz / d * step * 0.8 * side, z + bx / d * step * 0.8 * side
			if (m.tx - block.x) ^ 2 + (m.tz - block.z) ^ 2 < room * room then
				m.x, m.z, m.v = x, z, 0
				m.tell = 3
				return true -- its goal lies inside: near enough
			end
			break
		end
	end
	m.count = (m.count or m.id) + 1
	if
		m.count % 4 == 0
		and not m.brave
		and not self.env.Good(x, z, m.herd.land, m.habit.swims)
		and self.env.Good(m.x, m.z, m.herd.land, m.habit.swims)
	then -- who already stands wrong may walk out of it
		m.v = 0
		m.r += 0.5
		m.tell = 3
		return true -- water or a wall: here it stops and thinks of something else
	end
	m.x, m.z = x, z
	m.tell = max(m.tell, 2)
	local code = what
	if not code then
		code = if m.v > Config.WALK[m.size + 1] * 2.1 then RUN else WALK
		if code ~= m.act and (m.act == RUN or m.act == WALK) and m.v > Config.WALK[m.size + 1] * 1.8 then
			code = m.act -- between the two it stays what it is
		end
	end
	if m.act ~= code then
		m.act = code
		m.tell = 3
	end
	return false
end

-- On its way, or doing what it came for. true when there is nothing left to do.
function Life:Carry(m, dt: number, now: number, what: number?): boolean
	if m.tx then
		if not self:Move(m, dt, what) then
			return false
		end
		halt(m)
		m.till = now + (m.long or 0)
	end
	m.v = 0
	if m.face and not turn(m, m.face, dt) then
		if m.act ~= STAND and ACTS[m.act].moves then
			say(m, "stand")
		end
		return false
	end
	m.face = nil
	say(m, m.after or "stand")
	return now >= m.till
end

-- ─── Two of them ─────────────────────────────────────────────────────────────────────

function Life:Alone(m)
	local pair = m.pair
	if pair then
		pair.a.pair, pair.b.pair = nil, nil
		halt(pair.a)
		halt(pair.b)
		pair.a.till, pair.b.till = 0, 0
	end
end

function Life:Free(m): boolean
	return not (
		m.held
		or m.notice
		or m.pair
		or m.gone
		or m.perch
		or m.herd.asleep
		or m.herd.trip
		or m.herd.scene
	)
end

function Life:Pair(a, b, kind: string, now: number)
	local pair =
		{ a = a, b = b, kind = kind, at = now, till = now + 14, turns = 0, angle = to(b.x, b.z, a.x, a.z) }
	a.pair, b.pair = pair, pair
	halt(a)
	halt(b)
end

-- Somebody to play with: mostly of the own herd, now and then a neighbour of another family.
function Life:Mate(m, reach: number): any
	local best, near = nil, reach
	local function ask(list)
		for _, other in list do
			if other ~= m and abs(other.size - m.size) <= 1 and self:Free(other) then
				local d = sqrt((other.x - m.x) ^ 2 + (other.z - m.z) ^ 2) + self.rng:Next() * 10
				if d < near then
					best, near = other, d
				end
			end
		end
	end
	if self.rng:Next() < 0.25 then
		for _, herd in self.herds do
			if herd ~= m.herd and herd.awake and abs(herd.x - m.x) < 120 and abs(herd.z - m.z) < 120 then
				ask(herd.list)
			end
		end
	end
	if not best then
		ask(m.herd.list)
	end
	return best
end

function Life:_pair(m, now: number, dt: number)
	local pair = m.pair
	local first = pair.a == m
	local other = if first then pair.b else pair.a
	if now > pair.till or other.gone or other.held then
		self:Alone(m)
		return
	end
	local dx, dz = other.x - m.x, other.z - m.z
	local far = sqrt(dx * dx + dz * dz)
	local touch = 0.62 * (m.studs + other.studs)
	if pair.kind == "greet" or pair.kind == "wash" then
		if pair.met then
			m.v = 0
			if turn(m, to(m.x, m.z, other.x, other.z), dt) then
				say(
					m,
					if now < pair.met + 0.3 then "stand" elseif now < pair.met + 3 then "boop" else pair.last
				)
			end
			if now > pair.met + 5.6 then
				self:Alone(m)
			end
			return
		end
		if far < touch then
			pair.met = now
			pair.last = if self.rng:Next() < 0.5 then "happy" else "tailspin"
			return
		end
		m.tx, m.tz, m.speed = other.x, other.z, walks(m) * 1.3
		self:Move(m, dt)
		return
	elseif pair.kind == "follow" then
		-- The small one goes where the big one goes.
		if not first then
			if not m.tx and now >= m.till then
				self:_wander(m, now, 1)
			end
			self:Carry(m, dt, now)
			return
		end
		if far > touch * 1.3 then
			m.tx, m.tz = other.x + sin(other.r) * touch, other.z + cos(other.r) * touch
			m.speed = min(runs(m), walks(m) + max(0, far - touch) * 1.2)
			self:Move(m, dt)
		else
			m.v = 0
			say(m, if other.act == WALK then "stand" else ACTS[other.act].name)
		end
		return
	end
	-- Tag. The hunted one runs a wide bow around the middle of the herd, the hunter to where it will be.
	if pair.rest then
		m.v = 0
		turn(m, to(m.x, m.z, other.x, other.z), dt)
		say(m, pair.rest[if first then 1 else 2])
		if now > pair.restTill then
			pair.rest = nil
			if pair.turns >= 3 then
				self:Alone(m)
			else
				pair.a, pair.b = pair.b, pair.a
				pair.at = now
			end
		end
		return
	end
	if first then -- the hunter
		m.tx, m.tz = other.x - sin(other.r) * other.v * 0.25, other.z - cos(other.r) * other.v * 0.25
		m.speed = runs(m) * 1.06
		self:Move(m, dt, RUN)
		if far < touch or now > pair.at + 5.5 then
			pair.turns += 1
			pair.restTill = now + 1.9
			pair.till = max(pair.till, now + 8)
			pair.rest = if far < touch then { "bow", "tumble" } else { "sit", "bow" }
		end
	else
		pair.angle += dt * runs(m) / (3.4 * m.studs) * (if m.id % 2 == 0 then 1 else -1)
		local r = 3.6 * m.studs
		local wobble = 1 + 0.35 * sin(now * 2.1 + m.id)
		m.tx = pair.a.herd.x + sin(pair.angle) * r * wobble
		m.tz = pair.a.herd.z + cos(pair.angle) * r * wobble
		m.speed = runs(m)
		self:Move(m, dt, RUN)
	end
end

-- ─── What it feels like ──────────────────────────────────────────────────────────────

function Life:_wander(m, now: number, near: number?)
	local h, rng = m.herd, self.rng
	local dash = m.habit.gait == "dash" and rng:Next() < 0.5
	for _ = 1, 4 do
		local x, z
		if near or rng:Next() < 0.7 then
			local a, far = rng:Next() * TAU, (1.2 + rng:Next() * (if dash then 6 else 3)) * m.studs
			x, z = m.x + sin(a) * far, m.z + cos(a) * far
		else
			local a, far = rng:Next() * TAU, sqrt(rng:Next()) * h.r * 0.6
			x, z = h.x + sin(a) * far, h.z + cos(a) * far
		end
		local out = (x - h.x) ^ 2 + (z - h.z) ^ 2
		if out < (h.r * 1.1 + m.studs) ^ 2 or out < (m.x - h.x) ^ 2 + (m.z - h.z) ^ 2 then
			local free = self.env.Good(x, z, h.land, m.habit.swims)
			for _, other in h.list do
				if
					other ~= m and (other.x - x) ^ 2 + (other.z - z) ^ 2 < (0.6 * (other.studs + m.studs)) ^ 2
				then
					free = false
					break
				end
			end
			if free then
				go(m, x, z, if dash then runs(m) else walks(m), "stand", nil, 0.4 + rng:Next())
				return
			end
		end
	end
	m.till = now + 1
end

-- The one gesture of its family that points at something: somebody big, a small one to hide behind, another land.
function Life:Sign(m, now: number): boolean
	local h, sign = m.herd, m.habit.sign
	local act = if m.size >= 2 and HIGH[sign.act] then "awe" else sign.act
	if sign.to == "land" then
		local at = h.guest and Lands.ById[Lines.ById[m.line].world]
		if not at then
			local others = {}
			for _, land in Lands.List do
				if land.id ~= h.land and Lands.open(land.id) then
					table.insert(others, land)
				end
			end
			at = others[self.rng:Int(1, max(1, #others))]
		end
		if not at then
			return false
		end
		halt(m)
		m.face, m.after, m.till = to(m.x, m.z, at.x, at.z), act, now + 5
		return true
	end
	local big, near = nil, Config.SIGN.far ^ 2
	for _, p in self.players do
		local d = (p.x - m.x) ^ 2 + (p.z - m.z) ^ 2
		if p.size >= 2 and p.size > m.size and d < near then
			big, near = p, d
		end
	end
	if not big then
		return false
	end
	if sign.to == "hill" then
		halt(m)
		m.face, m.after, m.till = to(m.x, m.z, big.x, big.z), act, now + 5
		return true
	end
	local small, best = nil, Config.SIGN.small ^ 2
	local function look(one)
		local d = (one.x - m.x) ^ 2 + (one.z - m.z) ^ 2
		if one ~= m and one.size == 0 and d < best then
			small, best = one, d
		end
	end
	if m.size > 0 then
		for _, p in self.players do
			look(p)
		end
		for _, other in h.list do
			if not other.held and not other.notice then
				look(other)
			end
		end
	end
	if not small then
		return false
	end
	local dx, dz = small.x - big.x, small.z - big.z
	local d = max(0.1, sqrt(dx * dx + dz * dz))
	local back = 0.6 * (m.studs + small.studs)
	local x, z = small.x + dx / d * back, small.z + dz / d * back
	if not self.env.Good(x, z, h.land, m.habit.swims) then
		return false
	end
	go(m, x, z, runs(m), act, to(x, z, big.x, big.z), 5)
	return true
end

function Life:_feel(m, now: number)
	local rng, h = self.rng, m.herd
	if Aloft.Up(self, h, m, now) then
		return
	end
	if rng:Next() < Config.SIGN.often and self:Sign(m, now) then
		return
	end
	local likes = draw(m.line)
	local name = likes.names[rng:Weighted(likes.weights)]
	-- After a few steps it does something, after something it may take a few steps.
	if TWO[name] then
		local mate = not h.alone and self:Mate(m, 14 + 4 * m.studs)
		if mate then
			self:Pair(
				m,
				mate,
				if name == "tag" and m.size == 0 and rng:Next() < 0.3 then "follow" else name,
				now
			)
			return
		end
		name = "wander"
	end
	if name == "wander" then
		self:_wander(m, now)
		return
	elseif m.size >= 2 and (name == "boing" or name == "hop" or name == "roll" or name == "tailspin") then
		name = if rng:Next() < 0.5 then "stretch" else "shake" -- the big ones know that the ground would answer
	elseif m.size == 3 then
		local quiet = m.habit.hill or { "lie", "doze", "awe", "sit", "yawn", "look" }
		name = quiet[rng:Int(1, #quiet)]
	end
	local long = LONG[name] or OTHER
	local seconds = long[1] + rng:Next() * (long[2] - long[1])
	if m.size >= 2 then
		seconds *= 1.6
	end
	say(m, name)
	m.after = name
	m.till = now + seconds
end

-- ─── The herd ────────────────────────────────────────────────────────────────────────

local function within(hour: number, from: number, till: number): boolean
	if till - from >= 24 then
		return true
	elseif from <= till then
		return hour >= from and hour < till
	end
	return hour >= from or hour < till
end

-- Awake only because it is night at noon here (the law of shadow, NUMBERS.md 21.2). Whoever is up by day stays up.
function Life:Lent(h, hour: number): boolean
	local dark = self.env.Dark
	return dark ~= nil
		and not within(hour, h.from, h.till)
		and within(23, h.from, h.till)
		and dark(h.homeX, h.homeZ)
end

function Life:_out(h, hour: number): boolean
	return within(hour, h.from, h.till) or self:Lent(h, hour) or self:Storms(h)
end

-- Thunder over its land, and it is one of those who love it (or cannot sleep).
function Life:Storms(h): boolean
	return h.habit.storm ~= nil and not h.guest and self.env.Thunder ~= nil and self.env.Thunder(h.land)
end

-- In a storm they come in from the sea and leap in a long bow through the lagoon: a wedge, the first one in front, by the clock, so that they are where they
-- would be for whoever comes back. a = how far round.
local BOW = { x = -30, z = 175, wide = 150, long = 190, pace = 38 } -- from the home of the herd: its middle, half its width and length
local function wedge(h, m, now: number): (number, number)
	local row = (m.part + 1) // 2
	local back = row * 1.5 * h.unit
	local a = (now - h.trip.at) * BOW.pace / BOW.long - back / BOW.long
	local x, z = h.homeX + BOW.x + sin(a) * BOW.wide, h.homeZ + BOW.z + cos(a) * BOW.long
	local side = row * 1.1 * h.unit * (if m.part % 2 == 0 then 1 else -1)
	local dx, dz = cos(a) * BOW.wide, -sin(a) * BOW.long
	local d = sqrt(dx * dx + dz * dz)
	return x + dz / d * side, z - dx / d * side
end

-- Its place in the night.
local function bed(h, m): (number, number, number)
	local u, i = h.unit, m.part
	local big = m.size >= 2 and m.studs > u * 1.6
	if big then -- the large ones lie around the small ones
		local a = m.luck * TAU
		local r = 1.2 * m.studs
		return h.x + sin(a) * r, h.z + cos(a) * r, a + pi / 2
	elseif h.habit.sleep == "pile" then
		local a, r = i * 2.39996, 0.62 * u * sqrt(i + 0.4)
		return h.x + cos(a) * r, h.z + sin(a) * r, a + pi / 2
	elseif h.habit.sleep == "alone" then
		local a, r = i * 2.39996 + 1, 2.1 * u * sqrt(i + 0.6)
		return h.x + cos(a) * r, h.z + sin(a) * r, m.luck * TAU
	end
	local wide = max(3, math.ceil(sqrt(#h.chorus * 2)))
	return h.x + (i % wide - (wide - 1) / 2) * 0.95 * u, h.z + (i // wide) * 1.35 * u, 0.25 * (m.luck - 0.5)
end

local function sleeper(h, m): string
	return if h.habit.sleep == "guard" and m.part == 0 and #h.list > 1 then "sit" else "sleep"
end

-- Where they are together: at home in their sleep; by day in the clearing where one sees them best (Glade).
function Life:_stage(h)
	h.x, h.z = h.homeX, h.homeZ
	if h.still then
		return
	end
	if h.asleep or h.alone or not self.env.Glades then
		return
	end
	h.glades = h.glades or self.env.Glades(h.homeX, h.homeZ, h.r, h.land, h.habit.swims)
	local best = h.glades[1]
	if best then
		h.x, h.z = best.x, best.z
	end
end

function Life:_blocks(h)
	h.blockX, h.blockZ = h.x, h.z
	h.blocks = self.env.Blocks(h.x, h.z, h.r + 60)
end

-- Whoever has something better to do than stand on the ground is called together less often.
local function late(h): number
	return if h.perches and h.habit.up then 3 else h.habit.often or 1
end

-- Somebody comes near for the first time in a while: everybody is where the hour wants it.
function Life:_settle(h, now: number, hour: number)
	h.asleep = not self:_out(h, hour)
	h.scene, h.trip = nil, nil
	self:_stage(h)
	h.sceneAt = now + (8 + self.rng:Next() * 25) * late(h)
	h.driftAt = now + 30 + self.rng:Next() * 40
	local storm = h.habit.storm == "sea" and self:Storms(h)
	if storm then
		h.trip = { kind = "storm", at = 0, till = math.huge }
	end
	h.tripAt = now + 70 + self.rng:Next() * 120
	self:_blocks(h)
	for _, m in h.list do
		if not m.held and not h.own then
			self:Alone(m)
			halt(m)
			m.notice, m.v, m.face = nil, 0, nil
			Aloft.Off(m)
			if h.still then
				m.x, m.z, m.r = h.homeX, h.homeZ, h.still
				say(m, "sleep")
			elseif storm then
				m.x, m.z = wedge(h, m, now)
				m.till = 0
			elseif h.asleep and Aloft.Put(h, m, now, true, math.huge) then
				m.up = nil
			elseif
				not h.asleep
				and h.perches
				and self.rng:Next() < 0.8
				and Aloft.Put(h, m, now, false, 10 + self.rng:Next() * 80)
			then
				m.up = true
			elseif h.asleep then
				m.x, m.z, m.r = bed(h, m)
				say(m, sleeper(h, m))
			else
				for _ = 1, 6 do
					local a, far =
						self.rng:Next() * TAU,
						sqrt(self.rng:Next()) * (if h.glades then min(h.r * 0.75, 34) else h.r * 0.75)
					m.x, m.z = h.x + sin(a) * far, h.z + cos(a) * far
					if self.env.Good(m.x, m.z, h.land, m.habit.swims) then
						break
					end
				end
				m.till = now + self.rng:Next() * 5
				say(m, if self.rng:Next() < 0.6 then "graze" else "stand")
				m.after = "graze"
			end
			m.tell = 3
		end
	end
end

-- Where the nearest water begins, once found out. false = there is none.
function Life:_shore(h): any
	if h.shore == nil then
		h.shore = false
		for far = 12, h.r + 110, 8 do
			for turnOf = 0, 15 do
				local a = turnOf / 16 * TAU
				local x, z = h.homeX + sin(a) * far, h.homeZ + cos(a) * far
				if self.env.Height(x, z) < -0.4 then
					h.shore =
						{ x = h.homeX + sin(a) * (far - 9), z = h.homeZ + cos(a) * (far - 9), face = a + pi }
					return h.shore
				end
			end
		end
	end
	return h.shore
end

function Life:_plan(h, now: number, hour: number)
	local rng = self.rng
	local asleep = not self:_out(h, hour)
	if asleep ~= h.asleep then
		h.asleep = asleep
		h.scene, h.trip = nil, nil
		self:_stage(h)
		h.woke = now
		h.sceneAt = now + 25
		h.tripAt = math.max(h.tripAt, now + 60 + rng:Next() * 60) -- that time has run on in their sleep: first they do what is theirs
		for _, m in h.list do
			self:Alone(m)
			halt(m)
			m.bedAt = now + m.luck * (if asleep then 9 else 12)
			m.up, m.laid = nil, nil
		end
	end
	if asleep or h.alone then
		return
	end
	local stormy = h.trip ~= nil and h.trip.kind == "storm"
	if h.habit.storm == "sea" and self:Storms(h) ~= stormy then
		h.scene = nil
		h.trip = if stormy then nil else { kind = "storm", at = 0, till = math.huge }
		self:_stage(h)
		h.sceneAt = now + 25
		for _, m in h.list do
			self:Alone(m)
			halt(m)
			m.till, m.after, m.there = now + 1 + m.luck * 2, "shake", nil
		end
	end
	local scene = h.scene
	if scene then
		if not scene.began then
			if scene.missing <= max(1, floor(#h.chorus * 0.2)) or now > scene.called + 9 then
				scene.began = now
			end
		elseif now > scene.began + scene.def.seconds then
			h.scene = nil
			h.sceneAt = now + (Config.SCENE[1] + rng:Next() * (Config.SCENE[2] - Config.SCENE[1])) * late(h)
			for _, m in h.chorus do
				halt(m)
				m.till = now + rng:Next() * 2.5
				m.face = nil
			end
		else
			scene.missing = 0
		end
		return
	end
	if h.trip then
		if now > h.trip.till then
			h.trip = nil
			h.sceneAt = max(h.sceneAt, now + 12)
			for _, m in h.list do
				halt(m)
				m.till = now + rng:Next() * 3
			end
		end
		return
	end
	if now >= h.sceneAt then
		local def = Scenes.list[h.habit.scene]
		if #h.chorus >= def.least then
			self:Scene(h, now)
			return
		end
		h.sceneAt = now + 60
	end
	if now >= h.tripAt and #h.list > 1 then
		h.tripAt = now + Config.TRIP[1] + rng:Next() * (Config.TRIP[2] - Config.TRIP[1])
		local shore = self:_shore(h)
		if shore and rng:Next() < 0.6 then
			h.trip =
				{ kind = "drink", x = shore.x, z = shore.z, face = shore.face, till = now + 55, at = now }
		else
			for _ = 1, 8 do
				local a, far = rng:Next() * TAU, h.r + 30 + rng:Next() * 70
				local x, z = h.homeX + sin(a) * far, h.homeZ + cos(a) * far
				if self.env.Good(x, z, h.land, false) then
					h.trip = { kind = "walk", x = x, z = z, till = now + 60, at = now, back = false }
					break
				end
			end
		end
		if h.trip then
			h.blocks = self.env.Blocks(h.homeX, h.homeZ, h.r + 170)
			for _, m in h.list do
				self:Alone(m)
				halt(m)
			end
		end
		return
	end
	if now >= h.driftAt then
		-- The grass is greener over there.
		h.driftAt = now + 35 + rng:Next() * 45
		local glades = h.glades
		if glades and #glades > 0 then
			-- From one clearing to the next; the best one the most often.
			local there = glades[if rng:Next() < 0.5 then 1 else rng:Int(1, #glades)]
			h.x, h.z = there.x, there.z
			return
		end
		local a, far = rng:Next() * TAU, sqrt(rng:Next()) * h.r * 0.5
		h.x, h.z = h.homeX + sin(a) * far, h.homeZ + cos(a) * far
	end
end

function Life:Scene(h, now: number)
	local def = Scenes.list[h.habit.scene]
	local x, z = h.x, h.z
	if not self.env.Good(x, z, h.land, h.habit.swims) then
		x, z = h.homeX, h.homeZ
	end
	h.scene = {
		def = def,
		x = x,
		z = z,
		called = now,
		began = nil,
		missing = #h.chorus,
		with = h.habit.with or {},
		seed = self.rng:Int(1, 1000),
		speed = walks(h.chorus[1]),
	}
	h.trip = nil
	for _, m in h.chorus do
		self:Alone(m)
		halt(m)
	end
end

function Life:_play(h, m, now: number, dt: number)
	local scene = h.scene
	local t = if scene.began then now - scene.began else 0
	local x, z, act, face, pace = scene.def.slot(m.part, #h.chorus, t, h.unit, scene.with, scene)
	x, z = x + scene.x, z + scene.z
	pace = pace or 1.4
	local dx, dz = x - m.x, z - m.z
	local far = sqrt(dx * dx + dz * dz)
	local close = 0.3 * m.studs + 0.15
	local moving = m.playing
	if far > (if moving then close * 0.7 else close * 1.3) then
		m.playing = true
		m.tx, m.tz = x, z
		local walk = walks(m)
		-- Whoever is behind hurries; who is nearly there goes as fast as its place does.
		m.speed = min(walk * pace * (1 + min(1.2, far / (3 * m.studs))), Config.RUN[m.size + 1] * 1.15)
		m.brave = true
		if not self:Move(m, dt, if scene.began and scene.def.does then CODE[scene.def.does] else nil) then
			if not scene.began and far > 1.2 * m.studs then
				scene.missing += 1
			end
			return
		end
	end
	m.playing = false
	halt(m)
	m.v = 0
	if face and not turn(m, face, dt) and ACTS[m.act].moves then
		say(m, "stand")
	elseif scene.began then
		say(m, act)
	else
		say(m, if act == "curl" or act == "sit" or act == "lie" then act else "stand")
	end
end

-- On the way together: each behind the one before it, the first one knows where to.
function Life:_trip(h, m, now: number, dt: number)
	local trip = h.trip
	if trip.kind == "storm" then
		m.tx, m.tz = wedge(h, m, now)
		if m.part == 0 then
			h.x, h.z = m.x, m.z -- the herd is where they are, so that whoever is near them is told
		end
		local far = sqrt((m.tx - m.x) ^ 2 + (m.tz - m.z) ^ 2)
		m.speed = BOW.pace + min(40, far * 0.9)
		m.brave = true
		self:Move(m, dt, CODE.skim)
		m.brave = nil
		return
	elseif trip.kind == "drink" then
		if not m.tx and not m.there then
			local off = (m.part - (#h.chorus - 1) / 2) * 1.15 * h.unit
			local x, z = trip.x + cos(trip.face) * off, trip.z - sin(trip.face) * off
			go(m, x, z, walks(m) * 1.8, "drink", trip.face + pi, 16 + m.luck * 9)
			m.there = trip
		end
		if m.there ~= trip then
			m.there = nil
			halt(m)
		elseif now > trip.at + m.part * 0.5 and self:Carry(m, dt, now) then
			-- Full. A look around, a shake, and home.
			m.there = trip
			m.after = if m.luck < 0.4 then "shake" elseif m.luck < 0.7 then "stand" else "sit"
			m.till = now + 60
		end
		return
	end
	local lead = h.chorus[1]
	if m == lead then
		if not m.tx then
			if m.there == trip then
				return
			end
			go(m, trip.x, trip.z, walks(m) * 1.5, "stand", nil, 2)
		end
		if self:Carry(m, dt, now) then
			m.there = trip
			trip.till = min(trip.till, now)
			h.x, h.z = m.x, m.z -- here it is nice; later the herd drifts home
			h.driftAt = now + 45
		end
		return
	end
	local before = h.chorus[m.part] or lead
	if before == m then
		before = lead
	end
	local gap = 0.75 * (m.studs + before.studs)
	local dx, dz = before.x - m.x, before.z - m.z
	local far = sqrt(dx * dx + dz * dz)
	if far > gap * 1.15 then
		m.tx, m.tz = before.x + sin(before.r) * gap * 0.8, before.z + cos(before.r) * gap * 0.8
		m.speed = min(runs(m), max(before.v, walks(m)) * (1 + max(0, far - gap) / (3 * m.studs)))
		self:Move(m, dt)
	else
		halt(m)
		m.v = 0
		say(m, "stand")
	end
end

function Life:_sleep(h, m, now: number, dt: number)
	if h.still then
		-- The hill that is none: it never turns over; one eye follows whoever stands before its face.
		say(m, if now < (m.peek or 0) then "doze" else "sleep")
		return
	end
	if now < (m.bedAt or 0) then
		self:Carry(m, dt, now)
		return
	elseif h.perches and m.act ~= CODE.sleep and Aloft.Bed(self, h, m, now) then
		return
	end
	if m.act == CODE.sleep then
		return
	end
	if not m.tx then
		local x, z, r = bed(h, m)
		-- Once is enough: where a cottage stands on its bed it lies down beside it.
		if not m.laid and (x - m.x) ^ 2 + (z - m.z) ^ 2 > (0.5 * m.studs) ^ 2 then
			m.laid = true
			go(m, x, z, walks(m), "yawn", r, 2.6)
		else
			m.after, m.face, m.till = if m.act == CODE.yawn then sleeper(h, m) else "yawn", r, 0
		end
	end
	if self:Carry(m, dt, now) and m.act == CODE.yawn then
		say(m, sleeper(h, m))
		m.after = sleeper(h, m)
	end
end

local CALM = 150 -- studs from the edge of a herd to the nearest player

-- It stands or sleeps where it is and has nothing on its mind.
local function idle(h, m): boolean
	return m.v == 0
		and not (m.tx or m.face or m.held or m.notice or m.pair or m.wake or m.perch or m.brave)
		and not (h.scene or h.trip)
end

function Life:_member(h, m, now: number, dt: number)
	if m.held then
		m.v = 0
		Aloft.Off(m)
		return
	end
	if m.notice then
		Aloft.Off(m) -- right in front of whoever looked up
		if Notice.Step(self, m, now, dt) then
			return
		end
		m.notice = nil
		halt(m)
		m.face, m.till, m.after = nil, now + 0.5, "stand"
		if h.asleep then
			m.bedAt = now + 2
		end
	end
	if m.wake then
		-- Somebody small has walked about on it: one eye opens, it has to sneeze, looks who that was, and sleeps on.
		local since = now - m.wake
		m.v = 0
		say(
			m,
			if since < 4.5
				then "doze"
				elseif since < 7.5 then "sneeze"
				elseif since < 11 then "lie"
				else "sleep"
		)
		if since > 11 then
			m.wake = nil
		end
		return
	end
	if m.perch and Aloft.Step(self, h, m, now, dt) then
		return
	end
	if h.asleep then
		self:_sleep(h, m, now, dt)
	elseif h.scene and h.chorus[m.part + 1] == m then
		self:_play(h, m, now, dt)
		m.brave = nil
	elseif h.trip then
		self:_trip(h, m, now, dt)
	elseif m.pair then
		self:_pair(m, now, dt)
	elseif h.woke and not m.up and now < h.woke + 20 then
		-- Morning: one after the other wakes, yawns and stretches.
		if now > (m.bedAt or 0) then
			local since = now - m.bedAt
			say(m, if since < 3 then "yawn" else "stretch")
			if since > 6.2 then
				m.up = true
				m.till = now
			end
		end
	elseif self:Carry(m, dt, now) then
		self:_feel(m, now)
	end
end

-- ─── Every tenth of a second ─────────────────────────────────────────────────────────

function Life:Step(now: number, hour: number, players: { any }, part: number, parts: number)
	self.now, self.players = now, players
	local herds = self.herds
	for index = part, #herds, parts do
		local h = herds[index]
		if not h or #h.list == 0 then
			continue
		end
		if h.own then
			local m = h.list[1]
			h.x, h.z, h.homeX, h.homeZ = m.x, m.z, m.x, m.z
			if (m.x - h.blockX) ^ 2 + (m.z - h.blockZ) ^ 2 > 40 ^ 2 then
				self:_blocks(h)
			end
		end
		if h.perches == nil then
			h.perches = self.env.Perches and self.env.Perches(h) or false
			h.also = h.perches and h.perches.also or nil
		end
		local near, also = 1e9, h.also
		for _, p in players do
			local d = (p.x - h.x) ^ 2 + (p.z - h.z) ^ 2
			if also then
				d = min(d, (p.x - also.x) ^ 2 + (p.z - also.z) ^ 2)
			end
			if d < near then
				near = d
			end
		end
		near = sqrt(near) - h.r
		if near > h.seen + (if h.awake then 2 * Config.WAKE else Config.WAKE) then
			h.awake = false
			h.last = now
			continue
		elseif not h.awake then
			h.awake = true
			h.last = now - 0.1
			h.noticeAt = now + 0.5
			self:_settle(h, now, hour)
		end
		local dt = min(0.25, now - h.last)
		h.last = now
		self:_plan(h, now, hour)
		if now >= h.noticeAt then
			h.noticeAt = now + 0.3
			Notice.Herd(self, h, players, now)
		end
		if h.scene then
			h.scene.missing = 0
		end
		-- Who stands about where nobody is near thinks only at every third turn; whoever moves always has its turn, or it would jerk.
		h.turn = (h.turn or 0) + 1
		local calm = near > CALM
		-- Backwards: one of them may leave while it is its turn.
		for i = #h.list, 1, -1 do
			local m = h.list[i]
			if m and not (calm and (h.turn + i) % 3 ~= 0 and idle(h, m)) then
				self:_member(h, m, now, dt)
			end
		end
	end
end

-- For pictures and specs: which of its acts are movements.
function Life.Moving(m): boolean
	return m.act == WALK or m.act == RUN or m.act == CREEP or m.act == FLEE
end

return Life
