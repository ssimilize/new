--[[
	Bout: one fight on its clock. It asks, waits, closes, lets Rules play the beat and tells what came of it. It knows nothing
	of players, lights or lands: `hooks` do (server/init.luau).

		local bout = Bout.new(hooks, { id, kind, hidden = boolean, foe = { side, brain, lag } })
		bout:Add(uid, side)                      in from the next change on        bout:Begin()
		bout:Answer(uid, beat, size, off)        bout:Use(uid, beat)        bout:Name(uid, beat, index)        each -> ok, why
		bout:Remove(uid)                         she has left                      bout:Stop()

	hooks   now() -> seconds       after(seconds, fn)       most(bout, uid) -> the largest size her lights allow now
	        size(bout, uid, index, size) -> ok, why         she becomes this: said to `big`, or refused
	        changed(bout)          the row in the state is old
	        beat(bout, result)     a clash is decided; it is seen at bout.ends
	        over(bout, won)        won = the side of `sides` has won; nil = it was stopped
	        silent(bout, uid)      she has not answered for some beats
	        sees(bout, uid, what)  only she hears: { kitten = boolean } or { body = 0..3 } of the other one, in a hidden fight

	bout.beat, bout.at (the foe changes), bout.ends (the clash), bout.turned (its body for this beat is public).
	`hidden`: nobody hears anything of the others before the beat has closed.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Brains = require(ReplicatedStorage.Systems.Ring.Brains)
local Config = require(ReplicatedStorage.Systems.Ring.Config)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Rules = require(ReplicatedStorage.Systems.Ring.Rules)
local Tricks = require(ReplicatedStorage.Systems.Ring.Tricks)

local Bout = {}
Bout.__index = Bout

function Bout.new(hooks, options)
	local foe = options.foe
	return setmetatable({
		hooks = hooks,
		id = options.id,
		kind = options.kind,
		hidden = options.hidden == true,
		foe = foe.side,
		foeUser = foe.user, -- a person sits there, not a brain
		brain = foe.brain or "even",
		lag = foe.lag or Config.LAG[1],
		early = foe.early or 0, -- it shows its new body so many seconds earlier
		rng = Rng.new(options.seed or 1),
		rules = Rules.fight({}, foe.side),
		members = {}, -- [uid] = { uid, side, from = first beat she is asked in, go = her answer, use, named, silent }
		phase = "new", -- new, open, over
		beat = 0,
		changes = 0,
		at = 0,
		ends = 0,
		from = 0, -- answers count from here on
		long = 2, -- seconds of this beat
		mine = -1, -- the body of the first opponent in the last beat
		turned = false,
		token = 0, -- what was planned for an older beat finds another number here
	}, Bout)
end

function Bout:Add(uid: string, side)
	local member = { uid = uid, side = side, from = self.beat + 1, silent = 0 }
	if self.phase == "open" and not self.turned and not self.hidden then
		member.from = self.beat
	end
	if uid ~= self.foeUser then
		self.rules.sides[uid] = side
	end
	self.members[uid] = member
	return member
end

function Bout:_plan(at: number, fn: () -> ())
	local token = self.token
	self.hooks.after(math.max(0, at - self.hooks.now()), function()
		if self.token == token and self.phase == "open" then
			fn()
		end
	end)
end

-- Is she asked in this beat?
function Bout:Asked(member): boolean
	return member.from <= self.beat and Rules.left(member.side) > 0
end

function Bout:Begin()
	self.phase = "open"
	self.ends = self.hooks.now() + Config.BOW - Config.beat(math.min(3, self.foe.most))
	self:_open(0)
end

-- The next beat. show = seconds that belong to what the last one has done.
function Bout:_open(show: number)
	self.token += 1
	self.beat += 1
	self.turned = false
	local from = self.ends + show
	self.from = self.ends
	local largest = self.foe.most
	for uid, member in self.members do
		member.go, member.use, member.named, member.told = nil, nil, nil, nil
		member.side.most = self.hooks.most(self, uid) or member.side.most
		if self.foeUser then
			largest = math.max(largest, member.side.most)
		end
	end
	self.long = Config.beat(math.min(3, largest))
	self.ends = from + self.long
	self.at = if self.hidden
		then from
		else math.max(
			from + 0.2,
			math.min(from + self.lag, self.ends - Config.CLOSE - Config.LEAST) - self.early
		)
	if not self.foeUser then
		self:_choose()
		for _, member in self.members do
			if member.side.see then -- it has slipped on paint: everybody sees at once what it becomes
				self.at = math.min(self.at, from + 0.2)
			end
		end
	end
	if not self.hidden then
		self:_plan(self.at - Config.LEAD, function()
			self.turned = true
			self.hooks.changed(self)
			self:_early()
		end)
	end
	self:_plan(self.ends - Config.CLOSE + Config.GRACE, function()
		self:_close()
	end)
	self.hooks.changed(self)
end

-- The brain chooses when the beat opens, long before anybody has answered.
function Bout:_choose()
	local side = self.foe
	local index = Rules.next(side)
	self.changes += 1
	self.up = side.last > (self.older or -1) -- the last step was upwards
	self.older = side.last
	self.go = {
		monster = index,
		body = Brains.pick(self.brain, {
			bodies = Rules.bodies(side, index),
			last = side.last,
			most = Rules.limit(side, index),
			beat = self.changes,
			mine = self.mine,
			hit = self.hit,
			up = self.up,
		}, self.rng),
		off = Brains.off(self.brain, self.rng),
	}
	-- A rival uses the trick of his monster as soon as it helps with the body he has chosen.
	local ready, fits = Rules.ready(side)
	if ready and side.act == index and table.find(fits, self.go.body) and self.rng:Next() < 0.6 then
		self.go.use = true
	end
end

function Bout:_trick(member): Tricks.Trick?
	local monster = member.use and member.side.team[member.side.act]
	return monster and Tricks.Powers[monster.power or ""] or nil
end

-- Who may know something of the other one before the beat closes, hears it, and nobody else does.
function Bout:_hint()
	for uid, member in self.members do
		local trick = self:_trick(member)
		local sees = trick and trick.sees or (if member.side.see then "kitten" else nil)
		if sees and not member.go and member.told ~= sees then
			local other = nil
			for name, one in self.members do
				if name ~= uid then
					other = one.go
				end
			end
			if other then
				member.told = sees
				self.hooks.sees(
					self,
					uid,
					if sees == "body" then { body = other.body } else { kitten = other.body == 0 }
				)
			end
		end
	end
end

-- Against one that hides nothing: she sees right now what it will be.
function Bout:_reveal()
	self.at = math.max(self.from, math.min(self.at, self.hooks.now() + 0.05))
	self.turned = true
end

function Bout:_index(member): number
	return member.named or Rules.next(member.side)
end

function Bout:_member(uid: string, beat: number): (any, string?)
	local member = self.members[uid]
	if not member or self.phase ~= "open" then
		return nil, "This fight is over."
	elseif beat ~= self.beat or self.hooks.now() > self.ends - Config.CLOSE + Config.GRACE then
		return nil, "Too late."
	elseif not self:Asked(member) or self.hooks.now() < self.from - Config.GRACE then
		return nil, "Not just now." -- the clash before this beat has not been seen yet
	elseif member.go then
		return nil, "Once a beat."
	end
	return member
end

-- itself = nobody has tapped, her screen lets the monster choose: that is silence as well.
function Bout:Answer(
	uid: string,
	beat: number,
	size: number,
	off: number,
	itself: boolean?
): (boolean, string?)
	local member, why = self:_member(uid, beat)
	if not member then
		return false, why
	end
	local index = self:_index(member)
	local bodies
	if member.use then
		local _, fits = Rules.ready(member.side)
		bodies = fits
	else
		bodies = Rules.bodies(member.side, index)
	end
	if not table.find(bodies, size) then
		return false, "It cannot become that now."
	end
	local ok, no = self.hooks.size(self, uid, index, size)
	if not ok then
		return false, no
	end
	member.go = { monster = index, body = size, off = math.clamp(off, 0.01, 1), use = member.use }
	member.silent = if itself then member.silent + 1 else 0
	self.hooks.changed(self)
	if self.hidden then
		self:_hint()
	end
	self:_early()
	return true
end

-- Her monster does its trick in this beat. Before the answer: the trick may ask for certain bodies.
function Bout:Use(uid: string, beat: number): (boolean, string?)
	local member, why = self:_member(uid, beat)
	if not member then
		return false, why
	elseif member.use or member.named or not Rules.ready(member.side) then
		return false, "Not just now."
	end
	member.use = true
	if self.hidden then
		self:_hint()
	elseif (self:_trick(member) :: any).sees then
		self:_reveal()
	end
	self.hooks.changed(self)
	return true
end

-- Another one of her team, for this beat. It hops in as a kitten, or in any body when the last one has sat down.
function Bout:Name(uid: string, beat: number, index: number): (boolean, string?)
	local member, why = self:_member(uid, beat)
	if not member then
		return false, why
	elseif member.use or not Rules.may(member.side, index) then
		return false, "Not just now."
	end
	member.named = index
	return true
end

-- Everybody has answered: what comes of it is known before the clash is seen.
function Bout:_early()
	if self.phase ~= "open" or not (self.turned or self.hidden) then
		return
	end
	local some = false
	for _, member in self.members do
		if self:Asked(member) then
			some = true
			if not member.go then
				return
			end
		end
	end
	if some then
		self:_close()
	end
end

function Bout:_close()
	local answers, gone = {}, {}
	for uid, member in self.members do
		if self:Asked(member) then
			if not member.go then
				-- Nobody has said anything: it chooses by itself, and it is not on the beat.
				local index = self:_index(member)
				local bodies = Rules.bodies(member.side, index)
				local body = bodies[self.rng:Int(1, #bodies)]
				self.hooks.size(self, uid, index, body)
				member.go = { monster = index, body = body, off = 1 }
				member.silent += 1
			end
			if member.silent >= Config.SILENT then
				table.insert(gone, uid)
			end
			answers[if uid == self.foeUser then "foe" else uid] = member.go
		end
	end
	answers.foe = answers.foe or self.go
	self.turned = true
	local result = Rules.step(self.rules, answers)
	result.beat = self.beat
	self.hit = result.lost > 0
	self.mine = -1
	for uid in self.rules.sides do
		if answers[uid] then
			self.mine = answers[uid].body
			break
		end
	end
	self.hooks.beat(self, result, answers)
	if result.over then
		self.phase = "over"
		self.won = result.over == "us"
		self.token += 1
		self.hooks.changed(self)
		self.hooks.after(math.max(0, self.ends - self.hooks.now()) + Config.OVER, function()
			self.hooks.over(self, self.won)
		end)
		return
	end
	local rests = next(result.rests) ~= nil
	self:_open(if rests then Config.REST elseif result.shaken > 0 then Config.SHOW else 0)
	for _, uid in gone do
		self.hooks.silent(self, uid)
	end
end

function Bout:Remove(uid: string)
	if not self.members[uid] then
		return
	end
	self.members[uid] = nil
	self.rules.sides[uid] = nil
	if self.phase == "over" then
		return
	elseif uid == self.foeUser or next(self.rules.sides) == nil then
		self:Stop()
		return
	end
	local standing = 0
	for _, side in self.rules.sides do
		standing += Rules.left(side)
	end
	if standing == 0 then -- the others are only watching: it is lost
		self.phase, self.won = "over", false
		self.token += 1
		self.hooks.over(self, false)
		return
	end
	self.hooks.changed(self)
	self:_early()
end

function Bout:Stop()
	if self.phase ~= "over" then
		self.phase = "over"
		self.token += 1
		self.hooks.over(self, nil)
	end
end

return Bout
