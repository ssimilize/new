--[[
	Yawn, server: way 29. Rules, and what a row says: shared/Yawn. Everybody who was a link takes one home.

		local way = Yawn.new(env)              env: what init.luau gives every way
		way:Look(now)                          every five seconds: is there somebody for whom one should be awake?
		way:Step(now)                          five times a second
		way:Begin(player, line) -> id | nil    line = four places (Sites)
		way:Where(player, land) -> { x, z } | nil      for the cap
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Chords.Config)
local Rules = require(ReplicatedStorage.Systems.Chords.Yawn)

local Yawn = {}
Yawn.__index = Yawn

local WAY = Rules.WAY
local HALF = 40 -- studs: so much of a large body counts at most
local ROOM = 7

function Yawn.new(env: any): any
	return setmetatable({ env = env, runs = {}, count = 0 }, Yawn)
end

local function tell(self: any, id: string)
	self.env.ctx:DirtyGlobal("yawns", id)
end

-- ─── Where, and for whom ─────────────────────────────────────────────────────────────

function Yawn:_line(land: string, near: any): any
	local best = 0
	for _, player in self.env.ctx:Players() do
		best = math.max(best, self.env.Most(player))
	end
	return self.env.Sites:Line(WAY, land, near, Rules.steps(best), ROOM)
end

function Yawn:Where(player: any, land: string?): any
	local here = self.env.Mount:Where(player)
	local to = land or here and here.land
	for _, run in self.runs do
		if run.row.land == to then
			return run.row.goal
		end
	end
	local line = to and self:_line(to, if here and here.land == to then here else nil)
	return line and line[4]
end

function Yawn:Look(_now: number)
	local env = self.env
	for _, player in env.ctx:Players() do
		local here = env.Mount:Where(player)
		if not here or not env.Wants(player, WAY) then
			continue
		end
		-- Whom a cap sent finds it awake by day as well: it never sleeps.
		if not Rules.night(env.Land:Hour()) and not env.Sent(player, WAY) then
			continue
		end
		local taken = false
		for _, run in self.runs do
			taken = taken or run.row.land == here.land
		end
		local line = not taken and self:_line(here.land, here)
		if line and env.Near(line, here.x, here.z) < Config.NEAR and env.Unseen(line) then
			self:Begin(player, line)
		end
	end
end

function Yawn:Begin(player: any, line: any): string?
	local env = self.env
	local here = env.Mount:Where(player)
	local wish = env.Friends:Wish(player, Rules.LINES, here.land)
	local who, links = env.Home(here.land), {}
	for i = 1, 3 do
		local at = line[i]
		local key = env.Wild:Spawn({
			line = who.line,
			stuff = who.stuff,
			size = 1,
			x = at.x,
			z = at.z,
			r = math.atan2(-(line[i + 1].x - at.x), -(line[i + 1].z - at.z)),
			way = WAY,
			life = Config.LIFE,
		})
		if key then
			env.Wild:Tell(key, "doze", Config.LIFE)
			table.insert(links, { key = key, x = at.x, z = at.z, size = 1, slept = false })
		end
	end
	local end_ = line[4]
	local goal = #links == 3
		and env.Wild:Spawn({
			line = if wish then wish.line else Rules.LINES[1],
			stuff = if wish then wish.stuff else who.stuff,
			size = 1,
			x = end_.x,
			z = end_.z,
			r = math.atan2(-(line[3].x - end_.x), -(line[3].z - end_.z)),
			way = WAY,
			life = Config.LIFE,
		})
	if not goal then
		for _, link in links do
			env.Wild:Remove(link.key, "over")
		end
		return nil
	end
	env.Wild:Tell(goal, "wow", Config.LIFE)
	local now = env.ctx:Exact()
	self.count += 1
	local id = "y" .. self.count
	links[1].slept = true
	local row = {
		land = here.land,
		goal = { key = goal, x = end_.x, z = end_.z },
		phase = "rest",
		at = now,
		till = now + 5,
		from = links[1],
		to = false,
		links = links,
		fails = 0,
	}
	self.runs[id] = { row = row, by = {}, line = if wish then wish.line else Rules.LINES[1], seen = now }
	env.ctx:Global().yawns[id] = row
	tell(self, id)
	return id
end

-- ─── Hand to hand ────────────────────────────────────────────────────────────────────

-- Where this one is now, and how large. nil: it is not there any more.
function Yawn:_now(who: any): any
	local env = self.env
	if who.user then
		local player = env.ctx:PlayerByUserId(who.user)
		local at = player and env.Mount:Where(player)
		local lead = at and env.Mount:Lead(player)
		return lead and { x = at.x, z = at.z, size = env.Big:Size(lead), player = player } or nil
	elseif string.sub(who.key, 1, 2) == "w_" then
		local one = env.Wild:Get(who.key)
		return one and { x = one.x, z = one.z, size = one.size } or nil
	end
	local stand = env.Stand(who.key)
	return stand and { x = stand.x, z = stand.z, size = stand.size, player = stand.owner } or nil
end

-- Everybody who could take it from here: sleepers, riders, friends who were set down, and the one it is meant for.
function Yawn:_links(run: any, at: any, from: any): { any }
	local env, row, list = self.env, run.row, {}
	local reach = Rules.reach(at.size) + HALF
	table.insert(list, { goal = true, key = row.goal.key, x = row.goal.x, z = row.goal.z, size = 1 })
	local known = {}
	for _, link in row.links do
		known[link.key] = link
		table.insert(list, link)
	end
	for _, player in env.Mount:Within(at.x, at.z, reach) do
		if player.UserId ~= from.user then
			local there = env.Mount:Where(player)
			local lead = env.Mount:Lead(player)
			if lead then
				local size = env.Big:Size(lead)
				table.insert(list, {
					user = player.UserId,
					x = there.x,
					z = there.z,
					size = size,
					half = math.min(HALF, env.Studs(size) / 2),
				})
			end
		end
	end
	for _, stand in env.Stands(at.x, at.z, reach) do
		if not known[stand.key] then
			table.insert(list, {
				key = stand.key,
				x = stand.x,
				z = stand.z,
				size = stand.size,
				half = math.min(HALF, env.Studs(stand.size) / 2),
				friend = true,
			})
		end
	end
	return list
end

local function begin(self: any, id: string, run: any, who: any, now: number)
	local row = run.row
	row.phase, row.at, row.till = "yawn", now, now + Rules.OPENS + Rules.LINGERS
	row.from, row.to = who, false
	if who.key and string.sub(who.key, 1, 2) == "w_" then
		self.env.Wild:Tell(who.key, "yawn", Rules.OPENS + 1)
	end
	tell(self, id)
end

local function sleeps(self: any, who: any)
	if who.key and string.sub(who.key, 1, 2) == "w_" then
		self.env.Wild:Tell(who.key, "sleep", Config.LIFE)
	end
end

-- It has faded: the last one that sleeps and is still there will yawn again.
local function fade(self: any, id: string, run: any, now: number)
	local row = run.row
	sleeps(self, row.from)
	local last = row.links[1]
	local best = math.huge
	for i = #row.links, 1, -1 do
		local link = row.links[i]
		local there = self:_now(link)
		if not there then
			table.remove(row.links, i) -- whistled back: the gap is open again
		elseif link.slept then
			local far = (there.x - row.goal.x) ^ 2 + (there.z - row.goal.z) ^ 2
			if far < best then
				best, last = far, link
			end
		end
	end
	row.phase, row.at, row.till = "rest", now, now + Rules.RESTS
	row.from, row.to = last, false
	row.fails += 1
	tell(self, id)
end

local function arrives(self: any, id: string, run: any, now: number)
	local row = run.row
	local who = row.to
	local there = self:_now(who)
	if who.key == row.goal.key then
		row.phase, row.at, row.till = "done", now, now + Rules.SLEEPS
		self.env.Wild:Tell(who.key, "yawn", Rules.SLEEPS)
		tell(self, id)
		return
	elseif not there then
		fade(self, id, run, now)
		return
	end
	if there.player then
		run.by[there.player.UserId] = true
	end
	who.x, who.z, who.size = there.x, there.z, there.size
	if who.key then
		who.slept = true
		if who.friend then
			who.friend = nil
			table.insert(row.links, who)
		end
	end
	begin(self, id, run, who, now)
end

local function finish(self: any, id: string, run: any)
	local env, row = self.env, run.row
	self:_drop(id, true)
	env.Wild:Remove(row.goal.key, "joined")
	local lines = { run.line, table.unpack(Rules.LINES) }
	for user in run.by do
		local player = env.ctx:PlayerByUserId(user)
		if player and env.Wild:Ready(player, WAY) then
			env.Give(player, WAY, lines, row.land, 1)
		end
	end
end

-- keep: the sleepers sleep on until nobody looks.
function Yawn:_drop(id: string, keep: boolean?)
	local env, row = self.env, self.runs[id].row
	self.runs[id] = nil
	env.ctx:Global().yawns[id] = nil
	tell(self, id)
	env.Sites:Drop(WAY, row.land)
	if not keep then
		env.Wild:Remove(row.goal.key, "over")
	end
	for _, link in if keep then {} else row.links do
		if string.sub(link.key, 1, 2) == "w_" then
			env.Wild:Remove(link.key, "over")
		end
	end
end

function Yawn:Step(now: number)
	local env = self.env
	for id, run in table.clone(self.runs) do
		local row = run.row
		if not env.Wild:Get(row.goal.key) then
			self:_drop(id)
			continue
		end
		if #env.Mount:Within(row.goal.x, row.goal.z, Config.GONE) > 0 then
			run.seen = now
		elseif now - run.seen > Config.WAITS then
			self:_drop(id)
			continue
		end
		if row.phase == "rest" then
			if now >= row.till then
				local there = self:_now(row.from)
				if there then
					begin(self, id, run, row.from, now)
				else
					fade(self, id, run, now)
				end
			end
		elseif row.phase == "yawn" then
			local at = self:_now(row.from)
			if not at then
				fade(self, id, run, now)
			elseif now >= row.at + Rules.OPENS then
				local links = self:_links(run, at, row.from)
				local i = Rules.next(at, links, row.goal)
				if i then
					local to = links[i]
					sleeps(self, row.from)
					local far = math.sqrt((to.x - at.x) ^ 2 + (to.z - at.z) ^ 2)
					row.phase, row.to = "drift", to
					row.at, row.till = now, now + Rules.seconds(far)
					tell(self, id)
				elseif now >= row.till then
					fade(self, id, run, now)
				end
			end
		elseif row.phase == "drift" and now >= row.till then
			arrives(self, id, run, now)
		elseif row.phase == "done" and now >= row.till then
			finish(self, id, run)
		end
	end
end

return Yawn
