--[[
	Braggart, server: way 10. It stands on its molehill all day and boasts; Dare starts a ring against it with a brain of its own, and what
	Ring.Over says decides. Whoever loses with her own thumb (`real`) gets it; who wins makes it sulk; who slept makes it yawn.

		local way = Braggart.new(env)          way:Look(now)  way:Step(now)  way:Begin(player, line)  way:Where(player, land)
		way:Dare(player, id)                   the prompt
		way:Over(player, told)                 Ring.Over
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigRules = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Chords.Config)
local Rules = require(ReplicatedStorage.Systems.Chords.Braggart)
local Brains = require(ReplicatedStorage.Systems.Ring.Brains)

local Braggart = {}
Braggart.__index = Braggart

local WAY = Rules.WAY
local SLACK = 10 -- studs the server is behind her

for name, round in Rules.ROWS do
	Brains.Rows[name] = {
		pick = function(view)
			return round[(view.beat - 1) % #round + 1]
		end,
		off = { 0.3, 1 },
	}
end

function Braggart.new(env: any): any
	return setmetatable({ env = env, runs = {}, count = 0 }, Braggart)
end

function Braggart:_mood(id: string, mood: string, now: number, seconds: number?)
	local run = self.runs[id]
	run.row.mood, run.row.at = mood, now
	run.till = seconds and now + seconds
	local act = ({ proud = "proud", sulk = "shy", bored = "yawn", won = "cheer" })[mood]
	if act then
		self.env.Wild:Tell(run.row.key, act, seconds or Config.LIFE)
	end
	self.env.ctx:DirtyGlobal("shows", id)
end

function Braggart:_line(land: string, near: any): any
	return self.env.Sites:Line(WAY, land, near, {}, Rules.ROOM)
end

function Braggart:Where(player: any, land: string?): any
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

function Braggart:Look(_now: number)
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

function Braggart:Begin(player: any, line: any): string?
	local env = self.env
	local here, at = env.Mount:Where(player), line[1]
	local wish = env.Friends:Wish(player, Rules.LINES, here.land)
	local who = wish or { line = Rules.LINES[1], stuff = env.Home(here.land).stuff }
	local key = env.Wild:Spawn({
		line = who.line,
		stuff = who.stuff,
		size = 0,
		x = at.x,
		z = at.z,
		r = math.atan2(-(here.x - at.x), -(here.z - at.z)),
		way = WAY,
		life = Config.LIFE,
	})
	if not key then
		return nil
	end
	self.count += 1
	local id, now = "b" .. self.count, env.ctx:Exact()
	local row = { land = here.land, key = key, x = at.x, z = at.z, mood = "proud", user = false, at = now }
	self.runs[id] = { row = row, who = who, seen = now }
	env.ctx:Global().shows[id] = row
	self:_mood(id, "proud", now)
	return id
end

function Braggart:Dare(player: any, id: string)
	local env, run = self.env, self.runs[id]
	local ctx = env.ctx
	local Ring = ctx:GetSystem("Ring")
	if not run or not Ring then
		ctx:Fail("It has gone.")
	elseif not env.Wants(player, WAY) then
		ctx:Fail("Not just now.")
	elseif run.row.user or run.row.mood ~= "proud" then
		ctx:Fail("It is busy with somebody.")
	elseif not env.Mount:Near(player, run.row.x, run.row.z, Rules.REACH + SLACK) then
		ctx:Fail("Go a little closer.")
	end
	local lead = env.Mount:Lead(player)
	local most = lead and BigRules.sizeOf(env.Big:Free(player) + BigRules.cost(env.Big:Size(lead))) or 0
	local fight, why = Ring:Start({ player }, {
		key = run.row.key,
		kind = "rival",
		line = run.who.line,
		stuff = run.who.stuff,
		size = Rules.SIZE,
		brain = Rules.brain(most),
	})
	if not fight then
		ctx:Fail(why or "Not just now.")
	end
	run.fight, run.row.user = fight, player.UserId
	self:_mood(id, "ring", ctx:Exact())
	return { fight = fight }
end

function Braggart:Over(player: any, told: any)
	local now = self.env.ctx:Exact()
	for id, run in self.runs do
		if run.fight ~= told.fight then
			continue
		end
		run.fight, run.row.user = nil, false
		run.seen = now
		if told.won or told.draw or not told.real then
			self:_mood(
				id,
				if told.won then "sulk" else "bored",
				now,
				if told.won then Rules.SULKS else Rules.BORED
			)
		else
			run.winner = player
			self:_mood(id, "won", now, Rules.BOWS)
		end
		return
	end
end

function Braggart:_drop(id: string)
	local env, row = self.env, self.runs[id].row
	self.runs[id] = nil
	env.ctx:Global().shows[id] = nil
	env.ctx:DirtyGlobal("shows", id)
	env.Sites:Drop(WAY, row.land)
	env.Wild:Remove(row.key, "over")
end

function Braggart:Step(now: number)
	local env = self.env
	for id, run in table.clone(self.runs) do
		local row = run.row
		if not env.Wild:Get(row.key) then
			self:_drop(id)
			continue
		end
		if run.winner and now >= run.till then
			local player = run.winner
			run.winner = nil
			run.leaves = now + Rules.STAYS
			if env.ctx:PlayerByUserId(player.UserId) == player and env.Wild:Ready(player, WAY) then
				env.Give(player, WAY, { run.who.line, table.unpack(Rules.LINES) }, row.land, 0)
			end
			self:_mood(id, "proud", now)
		elseif run.till and now >= run.till then
			self:_mood(id, "proud", now)
		end
		if row.user then
			-- She has gone in the middle of it.
			if not env.ctx:PlayerByUserId(row.user) then
				run.fight, row.user = nil, false
				self:_mood(id, "proud", now)
			end
			continue
		end
		-- One who has it goes; for whoever else is near and wants it, another one steps on the molehill for a while.
		local wanted = false
		for _, player in env.Mount:Within(row.x, row.z, Config.GONE) do
			wanted = wanted or env.Wants(player, WAY)
		end
		if wanted and not (run.leaves and now > run.leaves) or run.winner then
			run.seen = now
		elseif run.leaves and not wanted or now - run.seen > Config.WAITS then
			self:_drop(id)
		end
	end
end

return Braggart
