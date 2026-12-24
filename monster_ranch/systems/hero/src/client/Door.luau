--[[
	Door: what other lanes ask of a hero, one door for all of it (systems/hero/README.md has the list for them).

		Door.new(ctx, system, tools) -> door
		door:Feel(id)                                one of the eight Feelings, for everybody to see; the same one again ends it
		door:Held(key | false, at?, tall?, want?)    a finger lies on a thing, or has let go
		door:Do(name, how?, userId?) -> boolean      false = nobody of that id here, or no such word
		door:Give(from, to, count) -> boolean        light from hand to hand, two users: one throws, the other has it when it arrives

	A word is one of WORDS here (it needs its options to know which movement is meant), or any deed (Packages/Wear/Deeds), act or
	pose there is. On a monster her arms, back and head do it and her legs go on riding; on the ground all of her does it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Feelings = require(ReplicatedStorage.Systems.Hero.Feelings)
local Poses = require(ReplicatedStorage.Packages.Wear).Poses
local Calls, Deeds, Holds, Jobs = Poses.Calls, Poses.Deeds, Poses.Holds, Poses.Jobs

local Fond = require(script.Parent.Fond)

local Door = {}
Door.__index = Door

local THROW, FLIES = 0.24, 28 -- seconds before a light leaves her hand; and how fast it is, studs a second, at most so long:
local LATE = 0.9
local RESTS = 0.2 -- seconds after Big has the finger: now it is no tap any more, but a hand in the fur
local SLIDES = 0.25 -- so far it has gone, and it wants another size
local AGAIN = 60 -- seconds: a fight is not won twice (Ringside shows it when it happens, Ring.Ended comes when the picture goes)

-- Never the same of a list twice in a row, and on every screen the same one when somebody says which.
local function one(self: any, list: { string }, key: string, how: any): string
	local n = how.n or self.random:NextInteger(1, #list)
	if not how.n and list[n] == self.last[key] then
		n = n % #list + 1
	end
	n = (n - 1) % #list + 1
	self.last[key] = list[n]
	return list[n]
end

-- how -> name of the movement, and what of `how` goes along.
local WORDS: { [string]: (any, any) -> string? } = {
	-- a finger holds a thing: { at, want = 0..1, size = its size }
	reach = function(_, how)
		return if (how.size or 0) >= 2 then "reachboth" else "reach"
	end,
	pull = function(_, how) -- { at, count }
		return "pull" .. Deeds.Step(how.count or 1)
	end,
	pour = function(_, how)
		return "pour" .. Deeds.Step(how.count or 1)
	end,
	call = function(_, how) -- { size = 0..3 }
		return Calls.SIZE[(how.size or 0) + 1]
	end,
	power = function(_, how) -- { id = of content/Powers }
		return Calls.POWER[how.id]
	end,
	-- a kitten in her arms: { critter, game = "" | rub scratch rock lift still tickle hum look | sneeze cheek }; walker.Hero:Cradle()
	hold = function(_, how)
		return Holds.NAME[how.game or ""]
	end,
	job = function(_, how) -- { id = a place of systems/work }
		return Jobs.ACT[how.id]
	end,
	shove = function() -- nose to nose in a fight
		return "shove"
	end,
	won = function(self, how) -- { n? }
		return one(self, Calls.WON, "won", how)
	end,
	lost = function(self, how)
		return one(self, Calls.LOST, "lost", how)
	end,
	sing = function(_, how) -- { n = 1..3, low to high }
		return Poses.Life.SING[math.clamp(how.n or 2, 1, 3)]
	end,
	feel = function(self, how) -- { id = of Feelings, n? }
		local row = Feelings.Of[how.id]
		return row and one(self, row.acts, how.id, how)
	end,
}

function Door.new(ctx: any, system: any, tools: any): any
	local self = { ctx = ctx, system = system, tools = tools, random = Random.new(), last = {} }
	self.fond = Fond.new(ctx, system)
	return setmetatable(self, Door)
end

function Door:Step(dt: number)
	self.fond:Step(dt)
	local now = self.fond:Has()
	if now ~= (self.strokes == true) then
		self.strokes = now
		self.ctx.Cue:Publish("Felt", self.ctx.Player.UserId, if now then "fond" else "none")
		task.spawn(function()
			self.ctx.Net:Request("Feel", { id = if now then "fond" else "none", n = 1 })
		end)
	end
end

function Door:Do(name: string, how: any?, userId: number?): boolean
	local walker = self.system:Of(userId)
	if not walker then
		return false
	end
	local options = how or {}
	if name == "stop" then
		self.fond:End(userId)
		walker:Pose(nil)
		walker.Hero:Do(nil)
		return true
	end
	if name == "notice" then -- { at = a place or a function that gives one, seconds?, much = 0..1? }: she looks, and wakes for it
		if not options.at then
			return false
		end
		walker.Mind:Notice(options.at, options.seconds or 2.5, options.much)
		return true
	end
	if name == "fond" then -- her own monster beside her, until "stop"
		return self.fond:Begin(userId)
	end
	if name == "give" then -- { to = userId, count }
		return self:Give(userId or self.ctx.Player.UserId, options.to, options.count or 1)
	end
	local word = WORDS[name]
	local id = if word then word(self, options) else name
	local deed = id and Deeds.Any(id)
	if not deed then
		return false
	end
	if name == "job" then
		self.tools:Begin(walker, options.id)
	elseif name == "won" or name == "lost" then
		walker.Hero:Spirit(name, if name == "won" then 60 else 40)
		walker.shown = os.clock()
	end
	if deed.whole == id and not walker:Riding() then
		walker:Pose(id, options.seconds)
		if deed.touch then
			walker.Hero:Do(id, options)
		end
		return true
	end
	if deed.whole and not walker:Riding() then
		walker:Pose(deed.whole, options.seconds)
	end
	return walker.Hero:Do(id, options)
end

function Door:Give(from: number, to: number, count: number): boolean
	local giver, taker = self.system:Of(from), to and self.system:Of(to)
	if not giver or not taker or giver == taker or not giver.Hero:Ready() or not taker.Hero:Ready() then
		return false
	end
	-- Each keeps an eye on the other one.
	local function chest(walker: any): () -> Vector3?
		return function()
			return if walker.Hero._gone then nil else walker.Hero:At("waist").Position
		end
	end
	local out, into = giver.Hero:At("waist").Position, chest(taker)
	local where = taker.Hero:At("waist").Position
	self:Do("pour", {
		at = function()
			return into() or where
		end,
		count = count,
	}, from)
	taker.Mind:Notice(chest(giver), 2, 0.9)
	local way = (where - out).Magnitude
	task.delay(THROW + math.min(way / FLIES, LATE), function()
		if self.system:Of(to) == taker and not taker.Hero._gone then
			self:Do(if count >= 8 then "catchall" elseif count >= 2 then "catch" else "catch1", nil, to)
		end
	end)
	return true
end

-- What of my light lies in a friend's hand, or of theirs in mine: Big's loans say it ("u<user>", less than nothing = lent out).
local function between(loans: any): { [number]: number }
	local list = {}
	for _, loan in loans or {} do
		local user = tonumber(string.match(tostring(loan.key), "^u(%-?%d+)$"))
		if user then
			list[user] = loan.n
		end
	end
	return list
end

-- Which of the eight she shows now, if it is one that stays.
function Door:Feels(): string?
	local act, walker = self.felt, self.system:Of()
	if act and walker and (walker._gesture == act or walker.Hero:Deeds() == act) then
		for _, row in Feelings.LIST do
			if row.stays and table.find(row.acts, act) then
				return row.id
			end
		end
	end
	return nil
end

--[[
	A feeling of mine. Here it is seen in this frame, the others see it when the server has told them. One that stays (she sits, she
	dances, she sleeps) ends when it is chosen a second time, or when she does something else.
]]
function Door:Feel(id: string): boolean
	local ctx, row = self.ctx, Feelings.Of[id]
	local walker = self.system:Of()
	if not row or not walker then
		return false
	end
	local act = self.felt
	local shows = act ~= nil and (walker._gesture == act or walker.Hero:Deeds() == act)
	local ends = row.stays == true and shows and table.find(row.acts, act) ~= nil
	local n = 1
	if ends then
		self.felt = nil
		self:Do("stop")
	else
		self.felt = one(self, row.acts, id, {})
		n = table.find(row.acts, self.felt) :: number
		self:Do("feel", { id = id, n = n })
	end
	if id == "help" then
		local Ring = ctx:Get("Ring")
		if Ring and Ring.Help then
			Ring:Help()
		end
	end
	ctx.Cue:Publish("Felt", ctx.Player.UserId, if ends then "none" else id)
	task.spawn(function()
		ctx.Net:Request("Feel", { id = if ends then "none" else id, n = n })
	end)
	return true
end

-- ─── What the game says by itself ────────────────────────────────────────────────────

local function cost(size: number?): number
	return if size then Big.cost(size) else 0
end

-- What of a thing one takes hold of.
local function grip(thing: any): () -> Vector3
	return function()
		return thing.at + Vector3.new(0, (thing.tall or 2) * 0.55, 0)
	end
end

function Door:_lead(): string?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount.Lead and Mount:Lead()
end

-- The finger on her own monster beside her: it rests, or it has gone or wants to change its size.
function Door:_rests(on: boolean)
	if on == (self.rests ~= nil) then
		return
	elseif not on then
		self.rests = nil
		self.fond:End()
		return
	end
	local rests = {}
	self.rests = rests
	task.delay(RESTS, function()
		if self.rests == rests then
			self.fond:Begin()
		end
	end)
end

--[[
	A finger lies on a thing: she has it by its light, two fingers or both hands. want = 0..1, how far it is pulled; at, tall = where it is,
	if Big does not know it. key = false: let go. What she is doing with light already is not disturbed.
]]
function Door:Held(key: string | boolean, at: Vector3?, tall: number?, want: number?)
	local walker = self.system:Of()
	if not walker then
		return
	end
	local now = walker.Hero:Deeds()
	local holds = now == "reach" or now == "reachboth"
	if not key then
		self:_rests(false)
		if holds then
			walker.Hero:Do(nil)
		end
		return
	end
	if key == self:_lead() then
		local Mount = self.ctx:Get("Mount")
		-- Once her hand is in its fur a slide lets it grow under her hand.
		self:_rests(Mount.Afoot ~= nil and Mount:Afoot() and ((want or 0) < SLIDES or self.fond:On()))
		return
	end
	if now and not holds then
		return
	end
	local system = self.ctx:Get("Big")
	local thing = system and system.Find and system:Find(key :: any)
	if at or thing then
		self:Do("reach", {
			at = if thing then grip(thing) else at,
			size = if system then system:Size(key, thing and thing.natural) else 0,
			tall = tall,
			want = want,
		})
	end
end

--[[
	Light goes through her hands. Big says which size a thing has now; how many lights that was is the way it came or went.
	Into the one she rides: both palms down, and it throws her (Ride does that by itself).
]]
function Door:Start()
	local ctx = self.ctx
	ctx.Net:On("Felt", function(news: any)
		if news.user ~= ctx.Player.UserId and self.system:Of(news.user) then
			if news.id == "none" then
				self:Do("stop", nil, news.user)
			elseif news.id == "fond" then
				self:Do("fond", nil, news.user)
			else
				self:Do("feel", { id = news.id, n = news.n }, news.user)
			end
			ctx.Cue:Publish("Felt", news.user, news.id)
		end
	end)
	-- A finger lies on a thing: she reaches for it, in the same frame.
	ctx.Cue:Subscribe("Big.Held", function(key: any, at: Vector3?, tall: number?, want: number?)
		self:Held(key, at, tall, want)
	end)
	ctx.Cue:Subscribe("Big.Sized", function(key: string, size: number?, was: number?)
		-- Somebody else feeds the one they ride: that is in the key.
		local user = tonumber(string.match(key, "^m_(%d+)_"))
		if user and user ~= ctx.Player.UserId then
			local other = self.system:Of(user)
			if other and other:Riding() and cost(size) > cost(was) then
				self:Do("feed", { count = cost(size) - cost(was) }, user)
			end
			return
		end
		local system = ctx:Get("Big")
		local thing = system.Find and system:Find(key)
		-- Whose hand pulled a mushroom small: Big knows it of me, and takes who stands nearest to it for the others.
		local whose = ctx.Player.UserId
		if thing and key ~= self:_lead() and system.Giver then
			whose = system:Giver(key, thing.at)
		end
		local walker = whose and self.system:Of(whose)
		if not walker or not walker.Hero:Ready() then
			return
		end
		if key == self:_lead() then
			-- (Beside a fight she stands on the ground, there is no fur under her palms.)
			local count = cost(size) - cost(was)
			if count > 0 and walker:Riding() then
				self:Do("feed", { count = count })
			end
			return
		elseif not thing then
			return
		end
		local natural = thing.natural or 0
		local count = cost(size or natural) - cost(was or natural)
		if count ~= 0 then
			self:Do(
				if count > 0 then "pour" else "pull",
				{ at = grip(thing), count = math.abs(count) },
				whose
			)
		end
	end)
	-- Light from my hand into a friend's, or the other way. What goes home by itself after its time nobody throws.
	local lent = between(ctx.Store:Get("session.Big.loans"))
	ctx.Store:Watch("session.Big.loans", function(loans)
		local now, me = between(loans), ctx.Player.UserId
		for user, n in now do
			local more = n - (lent[user] or 0)
			if more < 0 then
				self:Give(me, user, -more)
			elseif more > 0 then
				self:Give(user, me, more)
			end
		end
		lent = now
	end)
	-- Whoever lets their monster use its power shows it with the whole body. What goes on by itself (a machine, a wonder) is nobody's call.
	ctx.Cue:Subscribe("Powers.Cast", function(told: any)
		if
			type(told) == "table"
			and told.user
			and not told.from
			and not told.meet
			and (told.step or 1) == 1
		then
			self:Do("power", { id = told.power }, told.user)
		end
	end)
	-- However it went, for a minute one sees it on her. Who has shown it already (the last star of the fight) does not twice.
	ctx.Cue:Subscribe("Ring.Ended", function(won: boolean?)
		local mine = self.system:Of()
		if mine and won ~= nil and os.clock() - (mine.shown or -math.huge) > AGAIN then
			self:Do(if won then "won" else "lost")
		end
	end)
	ctx.Cue:Subscribe("Big.Refused", function()
		self:Do("no")
	end)
end

return Door
