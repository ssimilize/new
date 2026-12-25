--[[
	A full server, headless: n mock players of the open world at once, each with the save of somebody after her first evening. They
	ride (some as large as a hill), do activities, hold paws, fight, build at home, pull at a Hill, leave and come back, by a seed.
	What the server does is measured by name: every timer (file and line), every action, every message with its size as JSON.

		local crowd = Crowd.new({ Loader, TestKernel, MockAdapters }, { players = 12, seed = 1, save = <data of a player> })
		crowd:Run(seconds)          crowd:Reset()  forgets what was measured so far
		crowd:Report() -> numbers   crowd:Heap() -> MB, after a full round of the collector
		crowd:Visitors(count) -> { mb = MB each one leaves behind, alive = player objects somebody still holds }

	Used by labs/full/server.luau (the table) and core/tests/FullServer.spec.luau (the limits).
]]

local serde = require("@lune/serde")

local Crowd = {}
Crowd.__index = Crowd

local FRAME = 1 / 30
local TELL = 5 -- walks a second, as the client sends them
-- what they do, of a hundred
local MIX = {
	{ "ride", 45 },
	{ "task", 15 },
	{ "hold", 10 },
	{ "fight", 10 },
	{ "home", 10 },
	{ "hill", 5 },
	{ "leave", 5 },
}
local GRANTS = {
	"friend",
	"toon",
	"plush",
	"jelly",
	"step_3",
	"step_7",
	"step_9",
	"pages_25",
	"pages_50",
	"pages_75",
	"champions_9",
}
local THINGS = { "toon/cottage", "toon/sheep", "toon/cottage" }

local clock = os.clock

-- Always the same arithmetic, once a frame: when this takes longer than usual, it was the PC and not the server.
local function yardstick(): number
	local began, x = clock(), 0
	for i = 1, 20000 do
		x = (x * 31 + i) % 65537
	end
	return clock() - began + x * 0
end

local function bytes(value: any): number
	if type(value) == "buffer" then
		return buffer.len(value)
	end
	local ok, text = pcall(serde.encode, "json", value)
	return if ok then #text else 0
end

-- slots = how many calls took up to 2^slot microseconds; peaks = the five longest, with their second
local function add(rows: any, name: string, seconds: number, at: number?)
	local row = rows[name]
	if not row then
		row = { name = name, calls = 0, total = 0, slots = table.create(24, 0), peaks = {} }
		rows[name] = row
	end
	row.calls += 1
	row.total += seconds
	local slot = math.clamp(math.ceil(math.log(math.max(seconds * 1e6, 1), 2)) + 1, 1, 24)
	row.slots[slot] += 1
	local peaks = row.peaks
	if #peaks < 5 or seconds > peaks[#peaks].s then
		table.insert(peaks, { s = seconds, at = math.floor(at or 0) })
		table.sort(peaks, function(a, b)
			return a.s > b.s
		end)
		peaks[6] = nil
	end
end

-- The same time without the longest calls (a module read for the first time, another program that took the core): each call counts at most
-- as much as four times the slot that ninety of a hundred stay below.
local function calm(row: any)
	local sum, most = 0, 24
	for slot = 1, 24 do
		sum += row.slots[slot]
		if sum >= row.calls * 0.9 then
			most = slot
			break
		end
	end
	row.usual = 2 ^ (most - 1) / 1e6 -- nine of ten calls are shorter
	local cut = 0
	for _, peak in row.peaks do
		cut += math.max(peak.s - row.usual * 4, 0)
	end
	row.calm = row.total - cut
	return row
end

-- How many values are in it, and how many of them are not as they were.
local function changed(new: any, old: any): (number, number)
	if type(new) ~= "table" then
		return 1, if new == old then 0 else 1
	end
	local all, other = 0, 0
	for key, value in new do
		local a, b = changed(value, if type(old) == "table" then old[key] else nil)
		all += a
		other += b
	end
	for key in if type(old) == "table" then old else {} do
		other += if new[key] == nil then 1 else 0
	end
	return all, other
end

function Crowd.new(tools: any, options: any)
	local Loader, TestKernel, MockAdapters = tools.Loader, tools.TestKernel, tools.MockAdapters
	local self = setmetatable({
		options = options,
		Loader = Loader,
		rng = Loader.get("Packages.Rng").new(options.seed or 1),
		people = {},
		byPlayer = {} :: any,
		now = 0,
		last = {}, -- what the observer has been sent, by path
		refused = {},
		scenes = {}, -- how often each thing was really done
	}, Crowd) :: any
	self.snapshots = {}
	self:Reset()

	local Scheduler = Loader.get("Core.Scheduler")
	local every = Scheduler.Every
	self.undo = function()
		Scheduler.Every = every
	end
	function Scheduler.Every(scheduler, interval: number, fn, name: string?)
		local source, line = debug.info(fn, "sl")
		source = string.gsub(tostring(source), "\\", "/")
		source = string.match(source, "systems/(.+)$") or string.match(source, "(core/.+)$") or source
		source = string.gsub(string.gsub(source, "%.luau.*$", ""), "/src/server", "")
		local label = string.format("%s:%d", source, line)
		return every(scheduler, interval, function(dt)
			local began = clock()
			self.inside = label
			fn(dt)
			self.inside = nil
			add(self.jobs, label, clock() - began, self.now - self.began)
		end, name)
	end

	local adapters = MockAdapters.new({ startTime = 86400 * 20000 + 17 * 3600 })
	self.adapters = adapters
	for _, name in { "Custom", "Economy", "Onboarding" } do
		adapters.Analytics[name] = function() end -- the mock would keep every player in its log
	end
	adapters.Transport.Fire = function(_, player, name, payload)
		self:_sent(player, "event", name, bytes(payload), 0)
		local one = self.byPlayer[player]
		if one and name == "Mount.Put" then
			one.x, one.z = payload.x, payload.z
			one.puts = (one.puts or 0) + 1
		elseif one and name == "Ring.Nose" then
			one.nose = payload
		end
	end
	adapters.Transport.Stream = function(_, player, name, packet)
		self:_sent(player, "stream", name, buffer.len(packet), 0)
		local one = self.byPlayer[player]
		if one and name == "Wild.Herd" then
			one.herd = packet
		end
	end
	adapters.Transport.SendState = function(_, player, message)
		if message.kind == "snapshot" then
			table.insert(self.snapshots, bytes(message.tree))
			return
		end
		for _, patch in message.patches do
			self:_patch(player, patch, "state")
		end
	end

	Loader.get("Content.Release").choose("wild")
	local h = TestKernel.new({ systems = tools.systems, mayFail = true, adapters = adapters })
	self.h, self.kernel = h, h.kernel
	self.kernel.Scheduler.Spread = true -- as in a real place
	for action, fn in self.kernel.Net._handlers do
		self.kernel.Net._handlers[action] = function(...)
			local began = clock()
			local result = table.pack(pcall(fn, ...))
			add(self.actions, action, clock() - began, self.now - self.began)
			if not result[1] then
				error(result[2], 0)
			end
			return table.unpack(result, 2, result.n)
		end
	end
	for _, name in
		{ "Mount", "Big", "Friends", "Land", "Tasks", "Hold", "Ring", "Wild", "Home", "Bag", "Hills" }
	do
		self[name] = h:System(name)
	end
	self.Rules = Loader.get("Content.Big")
	self.Lands = Loader.get("Content.Lands")
	self.Herd = Loader.require(Loader.game:GetService("ReplicatedStorage").Systems.Wild.Herd)
	self.Event = Loader.require(Loader.game:GetService("ReplicatedStorage").Systems.Hills.Event)
	self.HillRows = Loader.require(Loader.game:GetService("ReplicatedStorage").Systems.Hills.Config)
	self.failed = {}
	for _, name in h.names do
		if self.kernel:SystemState(name) ~= "ready" then
			table.insert(self.failed, name)
		end
	end
	for _, id in self.Lands.FIRST do -- the real server reads the things of the lands ahead (Land.Start), a little in each frame
		local land = self.Lands.ById[id]
		self.Land:Things(land.x, land.z, 900)
	end
	for n = 1, options.players do
		self:Join(9000 + n)
	end
	return self
end

function Crowd:Reset()
	self.jobs, self.actions, self.sends, self.waste, self.pc = {}, {}, {}, {}, {}
	self.steps, self.askeds, self.count = table.create(20000, 0), table.create(20000, 0), 0
	self.requests, self.bad, self.out, self.began = 0, 0, {}, self.now
	self.second, self.now0, self.worst = {}, -1, 0
end

function Crowd:_sent(player: any, kind: string, name: string, size: number, _n: number)
	local key = kind .. " " .. name
	local row = self.sends[key]
	if not row then
		row = { name = name, kind = kind, count = 0, bytes = 0 }
		self.sends[key] = row
	end
	row.count += 1
	row.bytes += size
	self.out[player.UserId] = (self.out[player.UserId] or 0) + size
	if math.floor(self.now) ~= self.now0 then
		self.now0 = math.floor(self.now)
		table.clear(self.second)
	end
	self.second[player.UserId] = (self.second[player.UserId] or 0) + size
	self.worst = math.max(self.worst, self.second[player.UserId])
end

function Crowd:_patch(player: any, patch: any, kind: string)
	local path = patch[1]
	local short = string.gsub(string.gsub(path, "%.u%d+", ".u#"), "[%a_]*%d[%w_]*", "#")
	self:_sent(player, kind, short, bytes(patch), 0)
	local first = self.people[1]
	if first and player == first.player then
		local all, other = changed(patch[2], self.last[path])
		self.last[path] = patch[2]
		local row = self.waste[short] or { name = short, count = 0, all = 0, changed = 0, bytes = 0 }
		self.waste[short] = row
		row.count += 1
		row.all += all
		row.changed += other
		row.bytes += bytes(patch)
	end
end

-- Which calls of the systems a timer spends its time in: every function of every system (and of the brains named here) is timed
-- while a timer runs, with all it calls itself. It costs time of its own: for a run of its own, to compare the lines of one timer.
function Crowd:Look()
	self.within = {}
	local function wrap(name: string, module: any)
		for key, fn in module do
			if type(fn) == "function" and key ~= "Init" and key ~= "Start" then
				module[key] = function(...)
					local label = self.inside
					if not label then
						return fn(...)
					end
					local began = clock()
					local result = table.pack(fn(...))
					add(self.within, label .. "  >  " .. name .. "." .. tostring(key), clock() - began)
					return table.unpack(result, 1, result.n)
				end
			end
		end
	end
	for name, entry in self.kernel._systems do
		wrap(name, entry.module)
	end
	local replicated = self.Loader.game:GetService("ReplicatedStorage")
	local server = self.Loader.game:GetService("ServerScriptService")
	wrap("Fits", self.Loader.require(replicated.Systems.Village.Fits))
	wrap("Life", self.Loader.require(server.Systems.Wild.Life))
	wrap("Notice", self.Loader.require(server.Systems.Wild.Notice))
	wrap("Sleep", self.Loader.require(server.Systems.Tasks.Sleep))
	wrap("Watch", self.Loader.require(replicated.Systems.Tasks.Watch))
end

-- ─── People ──────────────────────────────────────────────────────────────────────────

function Crowd:Join(user: number, one: any?): any
	local key = "player_" .. user
	if not self.adapters.store[key] and self.options.save then
		local data = serde.decode("json", serde.encode("json", self.options.save))
		self.adapters.store[key] = { data = data, v = 1 }
	end
	local player = { UserId = user, Name = "P" .. user, DisplayName = "P" .. user }
	if not one then
		one = { n = #self.people + 1 }
		table.insert(self.people, one)
	end
	one.player, one.user, one.knows, one.revs, one.herd, one.here = player, user, {}, {}, nil, true
	self.byPlayer[player] = one
	local began = clock()
	self.adapters._onAdded(player)
	add(self.jobs, "(join)", clock() - began)
	local n = 2 + (user * 7) % 10 -- from somebody new with three lights to somebody with all twelve
	for i = 1, n do
		self.Big:Grant(player, GRANTS[i])
	end
	if self.Friends:Get(player, "m1") then
		self.Friends:Order(player, { "m1" })
	end
	self:_free(one)
	local home = self.Lands.ById[self.Lands.FIRST[one.n % 3 + 1]]
	one.hub = if one.n % 2 == 0 then { x = 0, z = 60 } else { x = home.x, z = home.z }
	self.Mount:Put(
		player,
		one.hub.x + self.rng:Float(-90, 90),
		0,
		one.hub.z + self.rng:Float(-90, 90),
		"crowd"
	)
	self:_role(one)
	return one
end

function Crowd:Leave(one: any)
	self.byPlayer[one.player] = nil
	local began = clock()
	self.adapters._onRemoving(one.player)
	add(self.jobs, "(leave)", clock() - began)
	one.player, one.here = nil, false
end

function Crowd:_free(one: any)
	local why = self.Mount:Busy(one.player)
	if why and why ~= "ring" and why ~= "hold" then
		self.Mount:Give(one.player, why)
	end
end

function Crowd:_did(what: string)
	self.scenes[what] = (self.scenes[what] or 0) + 1
end

function Crowd:_role(one: any)
	local dice, role = self.rng:Float(0, 100), "ride"
	for _, row in MIX do
		dice -= row[2]
		if dice <= 0 then
			role = row[1]
			break
		end
	end
	one.role, one.till, one.goal, one.place, one.met = role, self.now + self.rng:Float(40, 90), nil, nil, nil
	one.size = nil
	self:_did("role " .. role)
end

function Crowd:Ask(one: any, action: string, args: any): (boolean, any)
	self.requests += 1
	local began = clock()
	local answer = self.kernel.Net:Invoke(one.player, action, args)
	self.asked += clock() - began
	for _, patch in answer.patches or {} do
		self:_patch(one.player, patch, "answer")
	end
	if answer.data ~= nil then
		self:_sent(one.player, "answer", action, bytes(answer.data), 0)
	end
	if not answer.ok then
		self.bad += 1
		local key = action .. ": " .. string.sub(tostring(answer.err), 1, 60)
		self.refused[key] = (self.refused[key] or 0) + 1
	end
	return answer.ok, answer.data
end

function Crowd:_be(one: any, size: number)
	local key = self.Mount:Lead(one.player)
	if key and self.Big:Size(key) ~= size and self.now > (one.sized or 0) then
		one.sized = self.now + 2
		self:Ask(one, "Big.Size", { key = key, size = size })
	end
end

-- A fifth of a second of the way. True when she is there.
function Crowd:_toward(one: any, x: number, z: number, near: number): boolean
	local dx, dz = x - one.x, z - one.z
	local far = math.sqrt(dx * dx + dz * dz)
	if far <= near then
		return true
	end
	local key = self.Mount:Lead(one.player)
	local step =
		math.min(far, self.Rules.SIZES[(if key then self.Big:Size(key) else 0) + 1].speed / TELL * 0.95)
	one.x += dx / far * step
	one.z += dz / far * step
	one.r = math.atan2(-dx, -dz)
	self:Ask(
		one,
		"Mount.Walk",
		{ x = one.x, y = math.max(self.Land:Height(one.x, one.z), 0), z = one.z, r = one.r }
	)
	return false
end

local acts = {} :: any

function acts.ride(self, one)
	if not one.size then
		one.size = self.rng:Pick({ 0, 1, 1, 1, 1, 2, 2, 3, 3 })
		self:_be(one, one.size)
	end
	if not one.goal then
		local far = if self.rng:Chance(0.7) then 260 else 600
		one.goal = { one.hub.x + self.rng:Float(-far, far), one.hub.z + self.rng:Float(-far, far) }
	end
	if self:_toward(one, one.goal[1], one.goal[2], 8) then
		one.goal = nil
		if self.rng:Chance(0.3) then
			self:_be(one, self.rng:Int(0, 3))
		end
	end
end

function acts.task(self, one)
	local Tasks, player = self.Tasks, one.player
	if not one.place then
		local best, near = nil, math.huge
		for _, row in Tasks:Open(self.Land:At(one.x, one.z), player) do
			local far = (row.x - one.x) ^ 2 + (row.z - one.z) ^ 2
			if not row.till and far * self.rng:Float(0.5, 2) < near then
				best, near = row, far
			end
		end
		if not best then
			one.role = "ride"
			return
		end
		one.place = best
	end
	local place = one.place
	if not one.begun then
		if self:_toward(one, place.x, place.z, 8) then
			one.begun = self:Ask(one, "Tasks.Begin", { task = place.id })
			self:_did(if one.begun then "activity begun" else "activity refused")
			if not one.begun then
				one.place = nil
				one.role = "ride"
			end
		end
		return
	end
	local fine, hint = pcall(Tasks.Hint, Tasks, player, nil)
	hint = fine and type(hint) == "table" and hint or nil
	if not hint then
		self:_toward(one, place.x + self.rng:Float(-12, 12), place.z + self.rng:Float(-12, 12), 1)
	elseif hint.size and not one.sizing then
		one.sizing = self.now + 1
		self:_be(one, hint.size)
	elseif hint.x and not self:_toward(one, hint.x, hint.z, hint.near or 2) then
		return
	elseif hint.key and self.now > (one.sized or 0) then
		one.sized = self.now + 1
		self:Ask(one, "Big.Size", { key = hint.key, size = hint.to })
	elseif hint.what and self.now > (one.acted or 0) then
		one.acted = self.now + 0.4
		self:Ask(one, "Tasks.Act", { task = place.id, what = hint.what, n = hint.n })
	end
	if one.sizing and self.now > one.sizing then
		one.sizing = nil
	end
end

-- It sits in her hands: played for eight seconds, its Big given back.
local function holds(self, one): boolean
	local now = self.Hold:Now(one.player)
	if not now then
		one.held = nil
		return false
	end
	one.held = one.held or self.now
	if self.now > one.held + 8 and not one.done then
		one.done = true
		self:Ask(one, "Hold.Done", { share = self.rng:Int(50, 100) })
	elseif self.now > one.held + 10 then
		one.held, one.done = nil, nil
		if self.Hold:Now(one.player) then
			self:Ask(one, "Hold.Give", { back = true })
		end
		self:_did("held to the end")
	end
	return true
end

function acts.hold(self, one)
	if holds(self, one) or self.now < (one.rest or 0) then
		return
	end
	one.rest, one.done = self.now + self.rng:Float(3, 8), nil
	local near = self.Wild:Near(one.x, one.z, 400)[1]
	if near and not self.Mount:Busy(one.player) then
		self.Hold:Offer(
			one.player,
			{ line = near.line, stuff = near.stuff, size = 1, way = "giveBack", lights = 1 }
		)
		self:_did("paw held")
	end
end

function acts.fight(self, one)
	local player = one.player
	local fight = self.Ring:Of(player)
	if not fight then
		if holds(self, one) or self.now < (one.rest or 0) then
			return
		end
		local foe = one.foe and self.Wild:Get(one.foe)
		if not foe then
			for _, row in self.Wild:Near(one.x, one.z, 500) do
				if not row.way and row.size < 3 and self.rng:Chance(0.5) then
					foe = row
					break
				end
			end
			if not foe then
				one.role = "ride"
				return
			end
			one.foe = foe.key
		end
		if self:_toward(one, foe.x, foe.z, 14) then
			one.rest, one.foe = self.now + 4, nil
			local ok = self:Ask(one, "Ring.Challenge", { key = foe.key })
			self:_did(if ok then "fight begun" else "fight refused")
		end
		return
	end
	local nose = one.nose
	if nose and nose.fight == fight.id and nose.beat ~= one.shoved then
		one.shoved = nose.beat
		self:Ask(one, "Ring.Shove", { fight = fight.id, beat = nose.beat, off = 50 })
	end
	local beat = fight.id .. " " .. fight.beat
	if one.beat ~= beat and fight.foe and not fight.over then
		one.beat = beat
		local side, best = fight.sides["u" .. one.user], 0
		for size = 0, 3 do
			local may = side and bit32.btest(tonumber(side.may) or 0, 2 ^ size)
			if may and self.Rules.clash(size, fight.foe.body) >= self.Rules.clash(best, fight.foe.body) then
				best = size
			end
		end
		self:Ask(one, "Ring.Answer", { fight = fight.id, beat = fight.beat, size = best })
	end
end

function acts.home(self, one)
	local site = self.Home:Site(one.player)
	if not site then
		one.role = "ride"
		return
	elseif not one.place then
		one.place = site
		self:Ask(one, "Home.Visit", { site = site.id })
		self:Ask(one, "Home.Hammer", { on = true })
		one.slots, one.rest = {}, self.now + 1
		for _, id in THINGS do
			self.Bag:Add(one.player, "thing", id, 1, "crowd")
		end
		return
	elseif self.now < one.rest then
		return
	end
	one.rest = self.now + self.rng:Float(0.8, 2.5)
	local at = { x = self.rng:Int(-24, 24), z = self.rng:Int(-24, 24), turn = self.rng:Int(0, 3) }
	local n = #one.slots
	if n < 3 then
		local ok, data =
			self:Ask(one, "Home.Place", { recipe = THINGS[n + 1], x = at.x, z = at.z, turn = at.turn })
		if ok then
			table.insert(one.slots, data.slot)
			self:_did("thing placed")
		else
			self.Bag:Add(one.player, "thing", THINGS[n + 1], 1, "crowd")
		end
	else
		local slot = self.rng:Pick(one.slots)
		if self.rng:Chance(0.6) then
			self:Ask(one, "Home.Move", { slot = slot, x = at.x, z = at.z, turn = at.turn })
		elseif self.rng:Chance(0.6) then
			self:Ask(one, "Big.Size", { key = "h_" .. one.user .. "_" .. slot, size = self.rng:Int(0, 1) })
		elseif self:Ask(one, "Home.Away", { slot = slot }) then
			table.remove(one.slots, table.find(one.slots, slot))
			table.insert(one.slots, 1, slot)
			table.remove(one.slots, 1)
		end
	end
end

function acts.hill(self, one)
	local see = self.Hills:Awake()
	if not see then
		acts.ride(self, one)
		return
	end
	local x, z = self.Event.at(see.leg, self.adapters.Clock.Unix())
	if see.mood == "itch" then
		local row = self.HillRows.ByKey[see.key]
		for n, spot in row and row.spots or {} do
			if (see.spots[n] or 100) < 100 and spot.kind ~= "light" then
				local sx, sz = self.Event.world(row, spot.x, spot.z)
				if self:_toward(one, sx, sz, spot.r * 0.6) then
					self:_be(one, spot.size)
					if self.now > (one.acted or 0) then
						one.acted = self.now + 0.55
						self:Ask(one, "Hills.Itch", { spot = n })
					end
				end
				return
			end
		end
	elseif self:_toward(one, x, z, 60) and self.now > (one.acted or 0) then
		one.acted = self.now + 0.55
		self:Ask(one, "Hills.Pull", { ms = 600 })
	end
end

function acts.leave(self, one)
	acts.ride(self, one)
	if self.now > one.till - 25 then
		self:_gone(one)
	end
end

function Crowd:_gone(one: any)
	self:_did(
		"left while "
			.. tostring(self.Mount:Busy(one.player) or (one.role == "leave" and "riding") or one.role)
	)
	self:Leave(one)
	one.back = self.now + self.rng:Float(5, 40)
end

function Crowd:_beat(one: any)
	if not one.here then
		if self.now >= one.back then
			self:Join(one.user, one)
		end
		return
	end
	local player = one.player
	if one.role == "home" and one.place and self.now > one.till then
		self:Ask(one, "Home.Hammer", { on = false })
	end
	local fighting = self.Ring:Of(player) or self.Hold:Now(player)
	if self.now > one.till and (not fighting or self.now > one.till + 60) then
		if self.Tasks and one.begun then
			self:Ask(one, "Tasks.Leave")
		end
		one.begun, one.foe = nil, nil
		self:_role(one)
	elseif (fighting or one.begun) and self.rng:Chance(0.0008) then
		self:_gone(one) -- in the middle of it: the line breaks, or a mother calls
		return
	end
	if not fighting then
		self:_free(one)
	end
	acts[one.role](self, one)
	if one.here and self.now > (one.looks or 0) then
		one.looks = self.now + 0.5
		self:_looks(one)
	end
end

-- What a phone asks for by itself: who is in this herd, what stands on the ranches near me.
function Crowd:_looks(one: any)
	if one.herd then
		local ids = {}
		for at = 0, buffer.len(one.herd) - 4 - self.Herd.ROW, self.Herd.ROW do
			local id = buffer.readu16(one.herd, 4 + at)
			if not one.knows[id] and #ids < 40 then
				one.knows[id] = true
				table.insert(ids, id)
			end
		end
		one.herd = nil
		if #ids > 0 then
			self:Ask(one, "Wild.Who", { ids = ids })
		end
	end
	for id, row in self.kernel.State:GlobalRoot("Home").sites or {} do
		if row and row.user ~= one.user and one.revs[row.user] ~= row.rev then
			local other = self.kernel:PlayerByUserId(row.user)
			local site = other and self.Home:Site(other)
			if site and (site.x - one.x) ^ 2 + (site.z - one.z) ^ 2 < 300 ^ 2 then
				one.revs[row.user] = row.rev
				self:Ask(one, "Home.Look", { site = id, rev = 0 })
				return
			end
		end
	end
end

-- ─── Time ────────────────────────────────────────────────────────────────────────────

function Crowd:Run(seconds: number, each: ((number) -> ())?)
	local frames = math.floor(seconds / FRAME + 0.5)
	local slow = math.floor(1 / FRAME / TELL)
	for frame = 1, frames do
		self.now += FRAME
		self.asked = 0
		if self.gong and self.now >= self.gong then
			self.gong = nil
			local ok = self.Hills:Wake("g_toon_1")
			self:_did(if ok then "gong" else "gong refused")
			for i, one in self.people do -- a third of all come when it wakes
				if one.here and i % 3 == 0 and not self.Mount:Busy(one.player) then
					one.role, one.till, one.begun, one.hub = "hill", self.now + 200, nil, { x = 300, z = -75 }
				end
			end
		end
		for i, one in self.people do
			if (frame + i) % slow == 0 then
				self:_beat(one)
			end
		end
		if each then
			each(self.now)
		end
		self.adapters.advance(FRAME)
		local began = clock()
		self.h:Step()
		local step = clock() - began
		add(self.pc, "yardstick", yardstick(), self.now - self.began)
		self.count += 1
		self.steps[self.count], self.askeds[self.count] = step, self.asked
	end
end

function Crowd:Heap(): number
	local least = math.huge
	for _ = 1, 3 do
		local probe = setmetatable({}, { __mode = "k" })
		probe[{}] = true
		while next(probe) ~= nil do
			local _garbage = table.create(1000, 0)
			least = math.min(least, gcinfo())
		end
	end
	return least / 1024
end

-- Newcomers who stay ten seconds, ride a little and go for good. What they leave behind.
function Crowd:Visitors(count: number): any
	local weak = setmetatable({}, { __mode = "k" }) :: any
	local before = self:Heap()
	for i = 1, count do
		local one = { n = 1 }
		local user = 500000 + i
		self:Join(user, one)
		weak[one.player] = true
		one.role, one.till = "ride", math.huge
		table.insert(self.people, one)
		self:Run(6)
		table.remove(self.people, table.find(self.people, one))
		if one.here then
			self:Leave(one)
		end
		self:Run(0.5)
		self.adapters.store["player_" .. user] = nil
		self.out[user] = nil
	end
	self:Run(5)
	local after = self:Heap()
	local alive = 0
	for _ in weak do
		alive += 1
	end
	return { mb = (after - before) / count, alive = alive, before = before, after = after }
end

local function list(rows: any, by: string): { any }
	local out = {}
	for _, row in rows do
		local copy = table.clone(row) -- the visitors who come afterwards are not counted here
		copy.peaks = row.peaks and table.clone(row.peaks)
		copy.slots = row.slots and table.clone(row.slots)
		table.insert(out, copy)
	end
	table.sort(out, function(a, b)
		return a[by] > b[by]
	end)
	return out
end

function Crowd:Report(): any
	local seconds = self.now - self.began
	local steps, frames, sum, both = {}, {}, 0, 0
	for i = 1, self.count do
		local step, asked = self.steps[i], self.askeds[i]
		table.insert(steps, step)
		table.insert(frames, step + asked)
		sum += step
		both += step + asked
	end
	table.sort(steps)
	table.sort(frames)
	local n = #steps
	local worst, all = self.worst, 0
	for _, size in self.out do
		all += size
	end
	local usual = 0
	for _, rows in { self.jobs, self.actions } do
		for _, row in rows do
			usual += calm(row).calm
		end
	end
	for _, rows in { self.pc, self.within or {} } do
		for _, row in rows do
			calm(row)
		end
	end
	local snapshot = 0
	for _, size in self.snapshots do
		snapshot = math.max(snapshot, size)
	end
	return {
		players = self.options.players,
		seconds = seconds,
		step = {
			mean = sum / n * 1000,
			median = steps[n // 2] * 1000,
			p99 = steps[math.ceil(n * 0.99)] * 1000,
			worst = steps[n] * 1000,
			frame = both / n * 1000,
			frame99 = frames[math.ceil(n * 0.99)] * 1000,
			perSecond = both / seconds * 1000,
		},
		usual = usual / seconds * 1000, -- ms a second without what happened once
		jobs = list(self.jobs, "calm"),
		actions = list(self.actions, "calm"),
		sends = list(self.sends, "bytes"),
		waste = list(self.waste, "bytes"),
		requests = self.requests / seconds,
		bad = self.bad,
		out = all / seconds,
		each = all / seconds / self.options.players,
		peak = worst,
		snapshot = snapshot,
		within = self.within and list(self.within, "calm"),
		pc = list(self.pc, "total"),
		scenes = table.clone(self.scenes),
		refused = self.refused,
		failed = self.failed,
	}
end

return Crowd
