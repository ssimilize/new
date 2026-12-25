--[[
	Bout: one fight on its clock. It asks, waits, closes, lets Rules play the beat and tells what came of it. It knows nothing
	of players, lights or lands: `hooks` do (server/init.luau).

				local bout = Bout.new(hooks, { id, kind, law = row of Laws?, hidden = boolean, patient = seconds | nil, foe = { side, brain, lag, more, ... } })
		bout:Add(uid, side, body)                in from the next change on        bout:Begin()
		bout:Answer(uid, beat, size, off)        bout:Use(uid, beat)        bout:Name(uid, beat, index)        each -> ok, why
	    the last word before the clash counts, for what and for when; Use and Name a second time take it back
				bout:Remove(uid)                         she has left                      bout:Stop()
		bout:Stay(uid, here)                     a body has not come to her phone: the first beat waits, Config.STAY at most; here = now it has


	hooks   now() -> seconds       after(seconds, fn)       most(bout, uid) -> the largest size her lights allow now
	        size(bout, uid, index, size) -> ok, why         she becomes this: said to `big`, or refused
	        	        light(bout, uid | "foe", side, n)      under a golden sky: so many lights more in this beat
	        changed(bout)           the row in the state is old
	        beat(bout, result)     a clash is decided; it is seen at bout.ends
	        over(bout, won)        won = the side of `sides` has won; nil = it was stopped, or bout.draw: both laugh
	        silent(bout, uid)      she has not answered for some beats
	        learn(bout, uid, was, had, body)   she chose this, after she was `was` and the other one `had`
	        sees(bout, uid, what)  only she hears: { kitten = boolean } or { body = 0..3 } of the other one, in a hidden fight

	bout.beat, bout.at (the foe changes), bout.ends (the clash), bout.turned (its body for this beat is public).
	`hidden`: nobody hears anything of the others before the beat has closed.
		`patient`: somebody new plays: the beat waits a moment for the first tap. `endless`: the very first fight, it waits for good, and for
	the one whose fight it is: a friend beside her holds nothing up and hurries nothing.

	foe     habit = somebody's own (Brains.learn)? brains = { habit of each monster }? moody = another habit with every body (old hills)? hops = it swaps like a master?
	        	        tells = its power is announced one beat before (bout.glows)?

	        feints = 0..1, how often it shows a wrong body first (bout.shown, while that stands there)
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
		hidden = options.hidden == true or options.law ~= nil and options.law.hidden == true,
		foe = foe.side,
		foeUser = foe.user, -- a person sits there, not a brain
		brain = foe.brain or "even",
		habit = foe.habit,
		brains = foe.brains or {},
		moody = foe.moody,
		hops = foe.hops,
		tells = foe.tells,

		glows = false,
		yawns = false, -- a dreamer: it will be a kitten in this beat, and shows that it is getting sleepy
		patient = options.patient or false, -- seconds
		endless = options.endless == true,
		nose = nil, -- a tie: { answers, gone, who = { [uid] = true }, kind, taps = { [uid] = 0..1 }, at, long }
		asleep = 0, -- beats in which nobody has answered
		stays = {}, -- [uid] = "waits" | "here": whose phone has asked the first beat to wait
		late = 0, -- seconds by which it has been put off

		draw = false,
		feints = foe.feints or 0,
		shown = nil,
		lag = foe.lag or Config.LAG[1],
		early = foe.early or 0, -- it shows its new body so many seconds earlier
		rng = Rng.new(options.seed or 1),
		rules = Rules.fight({}, foe.side, options.law),

		members = {}, -- [uid] = { uid, side, from = first beat she is asked in, go = her answer, use, named, silent,
		--                    beats she was asked in, those she tapped in, those she won }
		phase = "new", -- new, open, over
		beat = 0,
		changes = 0,
		at = 0,
		ends = 0,
		from = 0, -- answers count from here on
		long = 2, -- seconds of this beat
		slow = 0, -- ... so much longer than it would be (Ring:Slow)
		mine = -1, -- the body of the first opponent in the last beat
		turned = false,
		token = 0, -- what was planned for an older beat finds another number here
	}, Bout)
end

function Bout:Add(uid: string, side, body: number?)
	local member = {
		uid = uid,
		side = side,
		from = self.beat + 1,
		silent = 0,
		body = body,
		beats = 0,
		taps = 0,
		right = 0,
	}
	-- On the bridge the beat waits, so whoever comes in while it does still has a say in it.
	if
		self.phase == "open"
		and not self.hidden
		and not self.nose
		and (self.endless or self.lull or not self.turned)
	then
		member.from = self.beat
	end
	if uid ~= self.foeUser then
		-- With a second one nobody waits any more. And nobody makes it harder: its stars stay as they are (NUMBERS.md 22.2).
		if next(self.rules.sides) ~= nil then
			self.patient = self.endless and self.patient
		end
		self.rules.sides[uid] = side
		Rules.under(side, self.rules.law)

		self.rules.owner = self.rules.owner or uid
		self.rules.hers = self.endless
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
	self.began = self.hooks.now()
	self.hush = self.began -- since when nobody has said anything
	self.ends = self.began + Config.BOW
	self:_open(0)
end

-- A golden sky: whoever is behind has a light more in this beat.
function Bout:_light()
	local n = self.rules.law and self.rules.law.light
	if not n then
		return
	elseif not self.foeUser then
		self.hooks.light(self, "foe", self.foe, if Rules.behind(self.rules, "foe") then n else 0)
	end
	for uid, member in self.members do
		local behind = Rules.behind(self.rules, if uid == self.foeUser then "foe" else uid)
		self.hooks.light(self, uid, member.side, if behind then n else 0)
	end
end

-- A friend has put lights into her hand in the middle of a beat: what she may be is more at once, and the last word counts anyway.
function Bout:Lit(uid: string)
	local member = self.members[uid]
	if member and self.phase == "open" and not self.nose then
		member.side.most = math.max(member.side.most, self.hooks.most(self, uid) or 0)
		self.hooks.changed(self)
	end
end

-- The next beat. show = seconds that belong to what the last one has done.
function Bout:_open(show: number)
	self.token += 1
	self.beat += 1
	self.turned = false
	local from = self.ends + show
	self.from = if self.beat == 1 then self.began else self.ends -- a quick thumb may answer while they still come in
	self:_light()
	local largest = self.foe.most
	for uid, member in self.members do
		member.go, member.use, member.named, member.told, member.locked = nil, nil, nil, nil, nil
		member.side.most = self.hooks.most(self, uid) or member.side.most
		if self.foeUser then
			largest = math.max(largest, member.side.most)
		end
	end
	self.waiting = false
	self.lull = not self.foeUser
		and not self.endless
		and (self.asleep > 0 or self.beat == 1 and self.patient ~= false)
	self.long = if self.hidden then Config.PEOPLE else Config.beat(math.min(3, largest)) + self.slow
	self.ends = from + self.long
	self.at = if self.hidden
		then from
		else math.max(
			from + 0.2,
			math.min(from + self.lag, self.ends - Config.CLOSE - Config.LEAST) - self.early
		)
	if not self.foeUser then
		self:_choose()
		self.yawns = not self.hidden and self.brain == "dreamer" and self.go.body == 0 and self.foe.last ~= 0
		for _, member in self.members do
			if member.side.see and not self.hidden then -- it has slipped on paint: everybody sees at once what it becomes
				self.at = math.min(self.at, from + 0.2)
			end
		end
	end
	self.shown, self.honest = nil, self.at
	if not self.hidden then
		self.shown = self:_feint(self.at - Config.FEINT - from)
		if self.shown then
			self.at -= Config.FEINT
		end
	end
	self:_clock()
	self.hooks.changed(self)
	if self.hidden then
		self:_hint()
	end
end

-- What happens in this beat by itself, and when.
function Bout:_clock()
	self.token += 1
	if not self.hidden then
		if self.shown then
			self:_plan(self.honest - Config.LEAD, function()
				if self.shown then
					self.shown, self.at = nil, self.honest
					self.hooks.changed(self)
				end
			end)
		end
		self:_plan(self.at - Config.LEAD, function()
			self.turned = true
			self.hooks.changed(self)
		end)
	end
	self:_plan(self.ends - Config.CLOSE + Config.GRACE, function()
		if not (self.patient or self.lull) or self:_heard() then
			self:_close()
			return
		end
		self.waiting = true
		self.waits = if self.endless or self.lull then math.huge else self.patient
		if self.lull then
			self:_plan(self.hush + Config.GONE, function()
				self:_trot()
			end)
		elseif not self.endless then
			self:_plan(self.ends - Config.CLOSE + Config.GRACE + self.waits, function()
				self.ends += self.waits
				self:_close()
			end)
		end
	end)
end

-- The first beat waits until both bodies stand there on every phone that has asked for it. It is put off by the most there is at once,
-- so that a phone that says nothing more costs those seconds and no word; with the last "here" the bow begins there and then.
function Bout:Stay(uid: string, here: boolean)
	local member = self.members[uid]
	if self.phase ~= "open" or self.beat ~= 1 or not member or member.from > 1 then
		return
	elseif self.waiting or self.hooks.now() > self.ends - Config.CLOSE then
		return -- too late: they are about to run
	elseif here and self.stays[uid] ~= "waits" or not here and self.stays[uid] then
		return
	end
	self.stays[uid] = if here then "here" else "waits"
	local waits = false
	for name, word in self.stays do
		waits = waits or word == "waits" and self.members[name] ~= nil
	end
	local late = if waits then Config.STAY else math.clamp(self.hooks.now() - self.began, 0, Config.STAY)
	local by = late - self.late
	if by == 0 then
		return
	end
	self.late = late
	self.at += by
	self.honest += by
	self.ends += by
	self:_clock()
	self.hooks.changed(self)
end

-- A body it could take as well, and does not; nil = it is honest in this beat.
function Bout:_feint(room: number): number?
	if self.feints == 0 or room < 0.2 or self.go.use or self.rng:Next() >= self.feints then
		return nil
	end
	local others = {}
	for _, body in Rules.bodies(self.foe, self.go.monster) do
		if body ~= self.go.body then
			table.insert(others, body)
		end
	end
	return others[1] and others[self.rng:Int(1, #others)]
end

-- She has gone, or she looks at something else: it has waved and yawned, and now it has better things to do.
function Bout:_trot()
	self.phase, self.draw, self.won, self.away = "over", true, nil, true
	self.token += 1
	self.hooks.changed(self)
	self.hooks.after(Config.TROT, function()
		self.hooks.over(self, nil)
	end)
end

-- Does the beat wait for this one?
function Bout:_counts(uid: string): boolean
	return not self.endless or uid == self.rules.owner
end

-- Has anybody said something in this beat?
function Bout:_heard(): boolean
	for uid, member in self.members do
		if member.go and self:_counts(uid) then
			return true
		end
	end
	return false
end

-- A master sends the tired one out before its last star, and where Big gets used up the one that can only be a kitten any more.
-- -> the index of the one who hops in
function Bout:_hop(side): number?
	local now = side.team[side.act]
	local dark = side.burns and now ~= nil and now.lights <= 0
	if not self.hops or not now or not dark and now.stars < side.need - 1 or self.rng:Next() < 0.3 then
		return nil
	end
	local best = nil
	for index, monster in side.team do
		local fresh = if dark then monster.lights > 0 else monster.stars < now.stars
		if index ~= side.act and Rules.may(side, index) and fresh then
			if not best or monster.stars < side.team[best].stars then
				best = index
			end
		end
	end
	return best
end

-- The brain chooses when the beat opens, long before anybody has answered.
function Bout:_choose()
	local side = self.foe
	self.changes += 1
	local other = self:_hop(side)
	if other then
		self.go = { monster = other, body = 0, off = Brains.off(self.brain, self.rng) }
		-- Whoever hops in may do his trick at once: that is what makes them a team.
		local ready, fits = Rules.ready(side, other)
		if ready and table.find(fits, 0) and self.rng:Next() < 0.6 then
			self.go.use = true
		end
		return
	end
	local index = Rules.next(side)
	local brain = self.brains[index] or self.brain
	self.up = side.last > (self.older or -1) -- the last step was upwards
	self.older = side.last
	self.go = {
		monster = index,
		body = Brains.pick(brain, {
			bodies = Rules.bodies(side, index),
			last = side.last,
			most = Rules.limit(side, index),
			over = self:_over(),
			beat = self.changes,
			mine = self.mine,
			hit = self.hit,
			up = self.up,
			habit = self.habit,
			law = self.rules.law and self.rules.law.id,
		}, self.rng),
		off = Brains.off(brain, self.rng),
	}
	local ready, fits = Rules.ready(side, index)
	if not ready then
		self.glows = false
	elseif self.tells then
		-- A wild one: it glows for one beat, then it does it, whatever it has to become for that. A kitten never.
		if self.glows then
			self.go.use = true
			self.glows = false
			if not table.find(fits, self.go.body) then
				self.go.body = fits[self.rng:Int(1, #fits)]
			end
		else
			self.glows = side.most > 0
		end
	elseif table.find(fits, self.go.body) and self.rng:Next() < 0.6 then
		-- A rival uses the trick of his monster as soon as it goes with the body he has chosen.
		self.go.use = true
	end
end

-- How large may the largest of the others still be?
function Bout:_over(): number
	local most = 0
	for _, member in self.members do
		local index = Rules.next(member.side)
		most = if index > 0 then math.max(most, Rules.limit(member.side, index)) else most
	end
	return most
end

function Bout:_trick(member): Tricks.Trick?
	local monster = member.use and member.side.team[self:_index(member)]
	return monster and Tricks.Powers[monster.power or ""] or nil
end

-- Who may know something of the other one before the beat closes, hears it, and nobody else does.
function Bout:_hint()
	for uid, member in self.members do
		local trick = self:_trick(member)
		local sees = trick and trick.sees or (if member.side.see then "kitten" else nil)
		if sees and not member.go and member.told ~= sees then
			local other = self.go
			for name, one in self.members do
				if name ~= uid and (name == self.foeUser or uid == self.foeUser) then
					other = one.go
					if other then
						one.locked = true -- it has been seen: now it stands
					end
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
	self.turned, self.shown = true, nil
end

function Bout:_index(member): number
	return member.named or Rules.next(member.side)
end

function Bout:_member(uid: string, beat: number): (any, string?)
	local member = self.members[uid]
	if not member or self.phase ~= "open" then
		return nil, "This fight is over."
	elseif self.nose then
		return nil, "Too late." -- they stand nose to nose: what they are is decided
	elseif
		beat ~= self.beat
		or self.hooks.now()
			> self.ends - Config.CLOSE + Config.GRACE + (if self.waiting then self.waits else 0)
	then
		return nil, "Too late."
	elseif not self:Asked(member) or self.hooks.now() < self.from - Config.GRACE then
		return nil, "Not just now." -- the clash before this beat has not been seen yet
	elseif member.locked then
		return nil, "It has been seen."
	end
	return member
end

function Bout:Answer(uid: string, beat: number, size: number): (boolean, string?)
	local member, why = self:_member(uid, beat)
	if not member then
		return false, why
	end
	local index = self:_index(member)
	local bodies
	if member.use then
		local _, fits = Rules.ready(member.side, index)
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
	member.go = { monster = index, body = size, off = 1, use = member.use }
	member.silent, self.hush = 0, self.hooks.now()
	if self.waiting and self:_counts(uid) then
		self.ends = math.max(self.ends, self.hooks.now() + Config.CLOSE)
		self:_close()
		return true
	end
	self.hooks.changed(self)
	if self.hidden then
		self:_hint()
	end
	return true
end

-- Her monster does its trick in this beat: the trick may ask for certain bodies. Once more: it does not.
function Bout:Use(uid: string, beat: number): (boolean, string?)
	local member, why = self:_member(uid, beat)
	if not member then
		return false, why
	elseif member.use then
		if member.told or (self:_trick(member) :: any).sees then
			return false, "It is on its way."
		end
		member.use = nil
		if member.go then
			member.go.use = nil
		end
		self.hooks.changed(self)
		return true
	end
	local ready, fits = Rules.ready(member.side, self:_index(member))
	if not ready then
		return false, "Not just now."
	elseif member.go and not table.find(fits, member.go.body) then
		member.go = nil -- it does not go with that body: she is asked again
	end
	member.use = true
	if member.go then
		member.go.use = true
	end
	if self.hidden then
		self:_hint()
	elseif (self:_trick(member) :: any).sees then
		self:_reveal()
	end
	self.hooks.changed(self)
	return true
end

-- Another one of her team, for this beat. It hops in as a kitten, or in any body when the last one has sat down. The one that
-- stands there already: she has thought better of it.
function Bout:Name(uid: string, beat: number, index: number): (boolean, string?)
	local member, why = self:_member(uid, beat)
	if not member then
		return false, why
	elseif member.use or not Rules.may(member.side, index) then
		return false, "Not just now."
	end
	member.named = if index ~= member.side.act then index else nil
	if member.go then
		member.go = nil
		self.hooks.changed(self) -- what everybody has seen of her answer does not count any more
	end
	return true
end

-- A rope that reaches a team pulls in the one of the bench that has the most stars.
function Bout:_pull(answers: { [string]: any })
	for id, answer in answers do
		local side = if id == "foe" then self.foe else self.rules.sides[id]
		local other = if id == "foe" then self.rules.sides[next(self.rules.sides) :: any] else self.foe
		local trick = answer.use and Tricks.Powers[side.team[answer.monster].power or ""]
		if trick and trick.pulls and other then
			local best = nil
			for index, monster in other.team do
				if index ~= other.act and monster.stars < other.need then
					if not best or monster.stars > other.team[best].stars then
						best = index
					end
				end
			end
			answer.pull = best
		end
	end
end

function Bout:_close()
	local answers, gone = {}, {}
	self.asleep = if self:_heard() then 0 else self.asleep + 1
	for uid, member in self.members do
		if self:Asked(member) then
			if not member.go then
				-- Nobody has said anything: it stays as it is, and it is not on the beat.
				local index = self:_index(member)
				local body = Rules.stay(member.side, index, member.body)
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
	self:_pull(answers)
	self.turned, self.waiting = true, false
	local who = Rules.nose(self.rules, answers)
	if self.endless then -- the friend beside her bounces off, and nobody is asked for a tap
		for index = #who, 1, -1 do
			if not self:_counts(who[index]) then
				answers[table.remove(who, index) :: string].even = true
			end
		end
	end

	if #who > 0 then
		self:_nose(answers, gone, who)
	else
		self:_judge(answers, gone)
	end
end

-- Nose to nose. The bodies are known now, to everybody; what is asked is one tap.
function Bout:_nose(answers, gone, who: { string })
	self.token += 1
	local nose =
		{ answers = answers, gone = gone, who = {}, kind = {}, taps = {}, long = Config.RING, at = 0 }
	if self.foeUser then
		table.insert(who, self.foeUser)
	end
	for _, uid in who do
		nose.who[uid] = true
		if self.hooks.ties(self, uid) < Config.KIND then
			nose.kind[uid], nose.long = true, Config.SLOW
		end
	end
	nose.at = self.ends + (if self.hidden then Config.LATE else 0) + Config.NOSE + nose.long
	self.nose = nose
	self.hooks.nose(self, nose)
	self:_plan(nose.at + Config.WIDE + Config.GRACE, function()
		self:_shoved()
	end)
end

-- off = seconds beside the touch of the ring, before it below zero, as her device has seen it. It cannot have been later than now, nor
-- much longer ago than a message takes.
function Bout:Shove(uid: string, beat: number, off: number): (boolean, string?)
	local nose = self.nose
	if not nose or self.phase ~= "open" or beat ~= self.beat or not nose.who[uid] or nose.taps[uid] then
		return false, "Too late."
	end
	local late = self.hooks.now() - nose.at
	nose.taps[uid] = math.min(1, math.abs(math.clamp(off, late - Config.PING, late + 0.05)) / Config.WIDE)
	self.members[uid].silent, self.hush = 0, self.hooks.now()
	for other in nose.who do
		if not nose.taps[other] and self.members[other] then
			return true
		end
	end
	self:_shoved()
	return true
end

function Bout:_shoved()
	local nose = self.nose
	self.nose = nil
	self.token += 1
	self.ends = math.max(self.ends, self.hooks.now())
	local its = self.foeUser
	for uid in nose.who do
		local answer = nose.answers[if uid == its then "foe" else uid]
		local tap = nose.taps[uid]
		answer.off = if tap and nose.kind[uid] then 0 else tap or 1
		if not tap and (nose.kind[uid] or its and not nose.taps[its]) and nose.answers.foe.off <= 1 then
			answer.even = true
		end
	end
	if its and nose.answers.foe.even then -- a duel: one of them is new and has not tapped
		for uid in self.rules.sides do
			nose.answers[uid].even = true
		end
	end
	self:_judge(nose.answers, nose.gone)
end

function Bout:_judge(answers, gone)
	local result = Rules.step(self.rules, answers)
	result.beat = self.beat
	self.hit = result.lost > 0
	for uid, member in self.members do -- what she herself chose after what
		local body = member.go and member.silent == 0 and member.go.body
		if member.go then
			member.beats += 1
			member.taps += if body then 1 else 0
			local told = result.sides[uid]
			member.right += if told and told.won > 0 then 1 else 0
		end
		if body and self.hooks.learn then
			self.hooks.learn(self, uid, member.was or -1, member.had or -1, body)
		end
		local other = answers[if uid == self.foeUser then next(self.rules.sides) else "foe"]
		member.was, member.had = member.go and member.go.body, other and other.body
	end
	self.mine = -1
	for uid in self.rules.sides do
		if answers[uid] then
			self.mine = answers[uid].body
			break
		end
	end
	if result.shaken > 0 and self.moody then
		self.brain = Brains.HABITS[self.rng:Int(1, #Brains.HABITS)]
	end
	if not result.over and (self.asleep >= Config.ASLEEP or self.beat >= Config.LONGEST) then
		result.over = "both"
	end
	local more = self.hooks.beat(self, result, answers) -- seconds more at the end
	if result.over then
		self.phase = "over"
		self.draw = result.over == "both"
		self.won = if self.draw then nil else result.over == "us"
		self.token += 1
		self.hooks.changed(self)
		local film = result.shows == "film" -- it runs once more, backwards: that has to be seen to its end
		for _, side in result.sides do
			film = film or side.shows == "film"
		end
		local long = Config.OVER
			+ (if film then Config.FILM else 0)
			+ (if result.shaken > 0 then Config.SHRINK else 0)
			+ (more or 0)

		self.hooks.after(math.max(0, self.ends - self.hooks.now()) + long, function()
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
	if self.endless and self.rules.owner == uid then -- it was hers and nobody else's
		self:Stop()
		return
	elseif self.rules.owner == uid then -- it is the fight of whoever stands beside her now
		local others = {}
		for other in self.rules.sides do
			table.insert(others, other)
		end
		table.sort(others)
		self.rules.owner = others[1]
		for _, other in others do
			if Rules.left(self.rules.sides[other]) > 0 then
				self.rules.owner = other
				break
			end
		end
	end

	if self.phase == "over" then
		return
	elseif uid == self.foeUser or next(self.rules.sides) == nil then
		if self.kind == "friend" and next(self.members) then -- whoever is left sees who has gone, and that it is over
			self.phase, self.away, self.gone = "over", true, uid
			self.token += 1
			self.hooks.changed(self)
			self.hooks.after(Config.TROT, function()
				self.hooks.over(self, nil)
			end)
		else
			self:Stop()
		end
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
end

function Bout:Stop()
	if self.phase ~= "over" then
		self.phase = "over"
		self.token += 1
		self.hooks.over(self, nil)
	end
end

return Bout
