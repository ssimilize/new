--[[
	Note, server: way 8. Who sits where and how large he is, that is all it looks at. The three may belong to one or to three players.

		local way = Note.new(env)      way:Look(now)  way:Step(now)  way:Begin(player, line)  way:Where(player, land)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Chords.Config)
local Rules = require(ReplicatedStorage.Systems.Chords.Note)

local Note = {}
Note.__index = Note

local WAY = Rules.WAY
local HALF = 6 -- studs: a large one need not hit the middle

function Note.new(env: any): any
	return setmetatable({ env = env, runs = {}, count = 0, tick = 0 }, Note)
end

function Note:_line(land: string, near: any): any
	return self.env.Sites:Line(WAY, land, near, {}, Rules.ROOM)
end

function Note:Where(player: any, land: string?): any
	local here = self.env.Mount:Where(player)
	local to = land or here and here.land
	for _, run in self.runs do
		if run.row.land == to then
			return { x = run.row.x, z = run.row.z }
		end
	end
	local line = to and self:_line(to, if here and here.land == to then here else nil)
	return line and line[1]
end

function Note:Look(_now: number)
	local env = self.env
	for _, player in env.ctx:Players() do
		local here = env.Mount:Where(player)
		if not here or not env.Wants(player, WAY) then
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

function Note:Begin(player: any, line: any): string?
	local env = self.env
	local here, at = env.Mount:Where(player), line[1]
	local can = Rules.pick(env.Big:Pool(player))
	local wish = env.Friends:Wish(player, can, here.land)
	self.count += 1
	local id, now = "n" .. self.count, env.ctx:Exact()
	local row = {
		land = here.land,
		x = at.x,
		z = at.z,
		r = math.atan2(-(here.x - at.x), -(here.z - at.z)),
		on = { false, false, false },
		phase = "waits",
		tries = 0,
		line = if wish then wish.line else can[1],
		key = false,
		tx = 0,
		tz = 0,
		at = now,
	}
	self.runs[id] = { row = row, seen = now, song = "" }
	env.ctx:Global().notes[id] = row
	env.ctx:DirtyGlobal("notes", id)
	return id
end

function Note:_drop(id: string)
	local env, row = self.env, self.runs[id].row
	if row.key then
		env.Wild:Remove(row.key, "over")
	end
	env.Sites:Drop(WAY, row.land)
	self.runs[id] = nil
	env.ctx:Global().notes[id] = nil
	env.ctx:DirtyGlobal("notes", id)
end

function Note:_phase(id: string, phase: string, now: number)
	local row = self.runs[id].row
	row.phase, row.at = phase, now
	self.env.ctx:DirtyGlobal("notes", id)
end

-- The nearest one on each cushion; nobody sits on two. -> { hand | false }, { size | false }, "1,0,1"
function Note:_seats(row: any): (any, any, string)
	local env, all, on, sizes = self.env, {}, {}, {}
	local reach = Rules.WIDE + Rules.SEAT + HALF
	for _, player in env.Mount:Within(row.x, row.z, reach) do
		local at, lead = env.Mount:Where(player), env.Mount:Lead(player)
		if lead then
			table.insert(
				all,
				{ user = player.UserId, x = at.x, z = at.z, size = env.Big:Size(lead), who = player }
			)
		end
	end
	for _, stand in env.Stands(row.x, row.z, reach) do
		table.insert(all, { key = stand.key, x = stand.x, z = stand.z, size = stand.size, who = stand.owner })
	end
	for n = 1, 3 do
		local x, z = Rules.cushion(row, n)
		local best, index = math.huge, nil
		for i, one in all do
			local far = math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2) - math.min(HALF, env.Studs(one.size) / 4)
			if far < Rules.SEAT and far < best then
				best, index = far, i
			end
		end
		on[n] = index and table.remove(all, index) or false
		sizes[n] = on[n] and on[n].size
	end
	return on, sizes, table.concat({ tostring(sizes[1]), tostring(sizes[2]), tostring(sizes[3]) }, ",")
end

-- Somebody answers: it stands out in the land, away from the front, on dry ground.
function Note:_answer(id: string, run: any, line: string, now: number)
	local env, row = self.env, run.row
	local x, z = row.x, row.z
	for turn = 0, 11 do
		local a = row.r + math.pi + (if turn % 2 == 0 then 1 else -1) * (0.5 + turn * 0.27)
		local far = Rules.FAR[1] + (Rules.FAR[2] - Rules.FAR[1]) * ((turn * 5 + self.count) % 12) / 12
		local px, pz = row.x - math.sin(a) * far, row.z - math.cos(a) * far
		if env.Sites:Level(px, pz, row.land, 5) then
			x, z = px, pz
			break
		end
	end
	if x == row.x then
		return -- nowhere to stand: the next chord looks again
	end
	local key = env.Wild:Spawn({
		line = line,
		stuff = env.Home(row.land).stuff,
		size = 0,
		x = x,
		z = z,
		r = math.atan2(-(row.x - x), -(row.z - z)),
		way = WAY,
		life = 600,
	})
	if key then
		row.key, row.line, row.tx, row.tz = key, line, x, z
		run.chord, run.broken = Rules.CHORDS[line], nil
		run.by = {}
		for n, hand in run.on do
			run.by[n] = { who = hand.who, key = hand.key }
		end
		env.Wild:Tell(key, "call", 600)
		self:_phase(id, "answers", now)
	end
end

-- Whoever has sung may leave the cushion to fetch it, but nobody may become another size meanwhile.
function Note:_kept(run: any): boolean
	local env = self.env
	for n, one in run.by do
		if one.key then
			local stand = env.Stand(one.key)
			if not stand or stand.size ~= run.chord[n] then
				return false
			end
		else
			local lead = env.ctx:PlayerByUserId(one.who.UserId) == one.who and env.Mount:Lead(one.who)
			if not lead or env.Big:Size(lead) ~= run.chord[n] then
				return false
			end
		end
	end
	return true
end

function Note:_silent(id: string, run: any, now: number)
	local row = run.row
	if row.key then
		self.env.Wild:Remove(row.key, "over")
	end
	row.key, run.song = false, ""
	self:_phase(id, "waits", now)
end

function Note:_fetch(id: string, run: any, now: number)
	local env, row = self.env, run.row
	local one = env.Wild:Get(row.key)
	if not one then
		self:_silent(id, run, now)
		return
	end
	if self:_kept(run) then
		run.broken = nil
	else
		run.broken = run.broken or now
		if now - run.broken > Rules.KEEPS then
			self:_silent(id, run, now)
			return
		end
	end
	local cx, cz = Rules.cushion(row, 4)
	if row.phase == "answers" then
		for _, player in env.Mount:Within(one.x, one.z, Rules.FETCH) do
			if
				env.Wants(player, WAY)
				or run.by[1].who == player
				or run.by[2].who == player
				or run.by[3].who == player
			then
				env.Wild:Follow(row.key, player, Rules.FOLLOWS)
				run.with, run.till = player, now + Rules.FOLLOWS
				self:_phase(id, "comes", now)
				return
			end
		end
	elseif (one.x - cx) ^ 2 + (one.z - cz) ^ 2 < 45 ^ 2 then
		-- Near enough to see its cushion: it runs there by itself.
		env.Wild:Tell(row.key, "cheer", Rules.SITS + 4, cx, cz)
		run.sits = now + 5
		self:_phase(id, "sits", now)
	elseif now > run.till then
		env.Wild:Tell(row.key, "call", 600)
		self:_phase(id, "answers", now)
	end
end

function Note:_sit(id: string, run: any, now: number)
	local env, row = self.env, run.row
	local one, there = env.Wild:Get(row.key), false
	if one then
		local cx, cz = Rules.cushion(row, 4)
		there = (one.x - cx) ^ 2 + (one.z - cz) ^ 2 < 16
	end
	if there and not run.there then
		run.there = now
	end
	if not (run.there and now >= run.there + Rules.SITS or now >= run.sits + Rules.SITS) then
		return
	end
	local people, line, land = {}, row.line, row.land
	for _, hand in run.by do
		if not table.find(people, hand.who) then
			table.insert(people, hand.who)
		end
	end
	if not table.find(people, run.with) then
		table.insert(people, run.with)
	end
	self:_drop(id)
	for _, player in people do
		if env.ctx:PlayerByUserId(player.UserId) == player and env.Wild:Ready(player, WAY) then
			env.Give(player, WAY, { line, table.unpack(Rules.LINES) }, land, 0)
		end
	end
end

function Note:Step(now: number)
	local env = self.env
	for id, run in table.clone(self.runs) do
		local row = run.row
		if #env.Mount:Within(row.x, row.z, Config.GONE) > 0 then
			run.seen = now
		elseif now - run.seen > Config.WAITS then
			self:_drop(id)
			continue
		end
		local on, sizes, song = self:_seats(row)
		if song ~= run.shown then
			run.shown = song
			for n, hand in on do
				row.on[n] = hand and { user = hand.user or false, key = hand.key or false, size = hand.size }
			end
			env.ctx:DirtyGlobal("notes", id)
		end
		if row.phase == "answers" or row.phase == "comes" then
			self:_fetch(id, run, now)
		elseif row.phase == "sits" then
			self:_sit(id, run, now)
		elseif not (on[1] and on[2] and on[3]) then
			run.heard, run.since = nil, nil
			if row.phase ~= "waits" then
				self:_phase(id, "waits", now)
			end
		else
			if song ~= run.heard then
				run.heard, run.since = song, now
			elseif now - run.since >= Rules.STEADY and song ~= run.song then
				run.song, run.on = song, on
				local line = Rules.called(sizes)
				if line then
					self:_answer(id, run, line, now)
				else
					row.tries += 1
					self:_phase(id, "sings", now)
				end
			end
		end
	end
end

return Note
