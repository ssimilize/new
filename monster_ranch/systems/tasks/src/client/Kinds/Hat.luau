--[[
	The hat thief, as one sees it: a hat with small feet runs round a small hill, a bald little man after it with his arms in the air. The hat is
	far too large, so it bumps along blind; whoever comes near loud makes it dart off. Then the brim goes up, two eyes look round, and
	down again. Whoever is suddenly large right beside it blows the hat off: it flies to the man, one more on his head, and the thief
	stands there as it is, hides its face and has the next one on. After the last one all hats rain down.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Hat)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local THIEF = { toon = "inklet", plush = "nullkit", jelly = "brassling" }
local PACE = 0.8 -- radians a second while nobody is there
local SHY = 90 -- studs: from there on it is where the server says
local HIGH = 5 -- studs the thief has
local WORN = 6 -- how large its hat is
local MAN = 1.9 -- and one on the little man
local STACK = 2.3 -- studs from one hat on his head to the next
local OFF = 0.9 -- seconds a hat flies

local Hat = {}
Hat.__index = Hat

local function round(a: number): number
	return (a + math.pi) % (2 * math.pi) - math.pi
end

function Hat.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = frame,
		time = 0,
		flying = {},
		stack = {},
		a = state.now.a,
		heard = 0,
	}, Hat) :: any
	self.hill = shelf.Kit:Put("toon/task_hole", frame * TURN(0, place.turn or 0, 0))
	self.man = shelf.Kit:Put("toon/task_bald", frame * CF(-9, 0, 10))
	self:Show(state)
	return self
end

function Hat:_who(): any
	local ways = self.shelf.ctx.Store:Get("session.Tasks.ways")
	local row = ways and ways.hat
	return if row
		then { line = row.line, stuff = row.stuff }
		else { line = THIEF[self.place.land], stuff = Lands.ById[self.place.land].stuff }
end

function Hat:_wear(n: number)
	if self.worn then
		self.shelf.Kit:Drop(self.worn)
	end
	local name = self.plan.hats[n]
	self.worn = name and self.shelf.Kit:Put(name, self.frame, { scale = WORN }) or nil
end

function Hat:Show(state: any)
	local now, shelf = state.now, self.shelf
	local before = self.caught or now.caught
	self.now, self.done = now, state.till ~= false
	if self.seed ~= now.seed then
		self:_sweep()
		self.seed, self.plan = now.seed, Plan.make(now.seed)
		local who = self:_who()
		if self.thief then
			self.thief:Destroy()
		end
		self.thief = Thing.new(
			shelf,
			{ line = who.line, stuff = who.stuff, form = 1, size = 2, own = false, still = true },
			1
		)
		for n = 1, now.caught do -- she comes in the middle of it
			self:_stack(n, 0)
		end
		if not now.bald and not self.done then
			self:_wear(now.caught + 1)
		end
	elseif now.caught > before then
		self:_off(now.caught)
	elseif now.caught < before then
		self:_sweep() -- everybody has gone: it has stolen them again
		self:_wear(1)
	elseif not now.bald and not self.done and not self.worn then
		self:_wear(now.caught + 1)
		local at = self:_spot(self.a)
		shelf.Stage.Sound:Play("pop", { at = at, pitch = 1.3 })
		shelf.Stage.Fx:Burst("poof", at + V(0, HIGH, 0), { size = 1 })
	end
	self.caught = now.caught
	if self.done and not self.rained then
		self.rained = self.time + 1.1
	end
end

function Hat:_spot(a: number): Vector3
	local x, z = self.place.x + math.sin(a) * Plan.RING, self.place.z + math.cos(a) * Plan.RING
	return V(x, self.shelf.Ground(x, z), z)
end

-- ─── Hats ────────────────────────────────────────────────────────────────────────────

function Hat:_stack(n: number, takes: number)
	self.stack[n] = {
		model = self.shelf.Kit:Put(self.plan.hats[n], self.frame, { scale = MAN }),
		from = self:_spot(self.a) + V(0, HIGH, 0),
		born = self.time,
		takes = takes,
	}
end

function Hat:_off(n: number)
	local stage, at = self.shelf.Stage, self:_spot(self.a) + V(0, HIGH, 0)
	if self.worn then
		self.shelf.Kit:Drop(self.worn)
		self.worn = nil
	end
	self:_stack(n, OFF)
	stage.Sound:Play("whoosh", { at = at, pitch = 1.3 })
	stage.Sound:Play("pick", { at = at, pitch = 0.8 + n * 0.15 })
	stage.Fx:Burst("impact", at, { size = 1.6 })
	stage.Buzz("medium")
	local body = self.thief.model
	if body then
		body:Mood("scared")
		body:Squash(0.4)
	end
end

function Hat:_rain()
	local mouth = self:_spot(self.a) + V(0, HIGH, 0)
	for n, name in self.plan.lost do
		local a = n * 2.1 + self.a
		self.flying[n] = {
			model = self.shelf.Kit:Put(name, CF(mouth), { scale = MAN }),
			from = mouth,
			to = self:_spot(a),
			born = self.time + n * 0.14,
		}
	end
	self.shelf.Stage.Sound:Play("whoosh", { at = mouth, pitch = 0.8 })
	self.shelf.Stage.Fx:Burst("confetti", mouth, { size = 2 })
end

function Hat:_sweep()
	for _, list in { self.flying, self.stack } do
		for _, one in list do
			self.shelf.Kit:Drop(one.model)
		end
	end
	self.flying, self.stack, self.rained = {}, {}, nil
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- Where it is drawn: at its place on the ring, or on its way there; far from everybody it runs round and round.
function Hat:_move(dt: number, far: number): number
	local before = self.a
	if far > SHY and not self.done and not self.now.bald then
		self.a += PACE * dt
		return PACE
	end
	local want = Plan.at(self.now, self.shelf.Now())
	local gap = round(want - self.a)
	local most = Plan.SPEED * 1.6 / Plan.RING * dt
	self.a += math.clamp(gap, -most, most)
	return if dt > 0 then (self.a - before) / dt else 0
end

function Hat:_thief(dt: number, me: Vector3, far: number)
	local shelf, time = self.shelf, self.time
	local speed = self:_move(dt, far)
	local runs = math.abs(speed) > 0.25
	local at = self:_spot(self.a)
	local lift = if runs or far > SHY then 0 else (Plan.looks(self.now, shelf.Now()))
	local toMe = math.atan2(at.X - me.X, at.Z - me.Z)
	local turn = toMe
	if runs then
		turn = self.a + (if speed > 0 then -math.pi / 2 else math.pi / 2)
	elseif lift == 0 and not self.now.bald and not self.done then
		turn = self.a + math.sin(time * 0.9) * 1.3 -- it feels its way
	elseif lift > 0 then
		turn = toMe + math.sin(time * 6) * 0.5
	end
	-- shortest way round, so that it never flips
	self.turn = (self.turn or turn) + round(turn - (self.turn or turn)) * math.min(1, dt * 12)
	local bare = not self.worn
	local hop = if runs
		then math.abs(math.sin(time * 14)) * 0.8
		elseif self.done then math.abs(math.sin(time * 6)) * 1.4
		else 0
	local shake = if bare and not self.done then math.sin(time * 30) * 0.06 else 0
	local stand = CF(at + V(0, hop, 0)) * TURN(0, self.turn, shake)
	self.thief:Place(stand, HIGH)
	local body = self.thief.model
	body:Drive(if runs then math.abs(speed) * Plan.RING else if lift == 0 and not bare then 1.5 else 0, 0)
	local mood = if self.done then "happy" elseif bare then "scared" elseif lift > 0 then "excited" else "happy"
	if mood ~= self.mood then
		self.mood = mood
		body:Mood(mood)
	end
	if self.worn then
		-- down to its feet, up when it looks, wobbling when it bumps along
		local up = 0.7 + Ease.outCubic(lift) * HIGH * 0.72
		local wobble = math.sin(time * (if runs then 16 else 4)) * (if runs then 0.14 else 0.05)
		self.worn:PivotTo(stand * CF(0, up, 0) * TURN(-lift * 0.25, math.pi, wobble))
	end
	if lift > 0 and not self.up then
		shelf.Stage.Sound:Play("squeak", { at = at, pitch = 1.5, volume = 0.5 })
	end
	self.up = lift > 0
	self.dust = (self.dust or 0) - dt
	if runs and self.dust <= 0 then
		self.dust = 0.12
		shelf.Stage.Fx:Burst("dust", at, { size = 0.6 })
	end
	self:_hand(at, me, lift)
end

-- A finger, for whoever has not found it out: beside it and small, grow; loud again and again, be small.
function Hat:_hand(at: Vector3, me: Vector3, lift: number)
	local far, size = ((me - at) * V(1, 0, 1)).Magnitude, self.shelf.Size()
	local want: number? = nil
	if not self.done and self.now.caught == 0 and not self.now.bald and far < 70 then
		if size == 0 and far < Plan.reach(1) + 1 and lift == 0 then
			want = 1
		elseif size > 0 and self.heard >= 2 then
			want = 0
		end
	end
	if want ~= self.wants then
		self.wants = want
		if self.points then
			self.points()
			self.points = nil
		end
		local Hud = want and self.shelf.ctx:Get("Hud")
		if Hud then
			self.points = Hud:Finger("tap", want, 0)
		end
	end
end

function Hat:_people(me: Vector3)
	local time = self.time
	local at, thief = self.frame * V(-9, 0, 10), self:_spot(self.a)
	at = V(at.X, self.shelf.Ground(at.X, at.Z), at.Z)
	local toThief, toMe = math.atan2(thief.X - at.X, thief.Z - at.Z), math.atan2(me.X - at.X, me.Z - at.Z)
	local glad = self.done
	local hop = math.abs(math.sin(time * (if glad then 8 else 5))) * (if glad then 1.6 else 0.5)
	local man = CF(at + V(0, hop, 0)) * TURN(0, if glad then toMe else toThief, 0)
	self.man:PivotTo(man * TURN(if glad then 0 else 0.2 + math.sin(time * 10) * 0.08, 0, 0))
	for n, one in self.stack do
		local rest = man
			* CF(math.sin(time * 5 + n) * 0.12 * n, 5.7 + (n - 1) * STACK, 0)
			* TURN(0, n, math.sin(time * 5 + n) * 0.05)
		local t = if one.takes > 0 then math.min(1, (time - one.born) / one.takes) else 1
		if t < 1 then
			one.model:PivotTo(
				CF(one.from:Lerp(rest.Position, t) + V(0, math.sin(t * math.pi) * 14, 0))
					* TURN(t * 6, t * 9, 0)
			)
		else
			if one.takes > 0 then
				one.takes = 0
				self.shelf.Stage.Sound:Play("land", { at = rest.Position, pitch = 1.3 + n * 0.15 })
				self.shelf.Stage.Fx:Burst("hearts", rest.Position, { size = 0.9 })
			end
			one.model:PivotTo(rest)
		end
	end
	for n, one in self.flying do
		local t = math.clamp((time - one.born) / 1.3, 0, 1)
		one.model:PivotTo(
			CF(one.from:Lerp(one.to, t) + V(0, math.sin(t * math.pi) * 16, 0))
				* TURN(if t < 1 then t * 6.3 else 0, t * 7 + n, 0)
		)
	end
end

function Hat:Step(dt: number)
	self.time += dt
	local me = self.shelf.Mount:Place().Position
	local far = ((me - self.frame.Position) * V(1, 0, 1)).Magnitude
	if far > SHY then
		self.heard = 0
	end
	if self.rained and self.time >= self.rained and #self.flying == 0 then
		self:_rain()
	end
	self:_thief(dt, me, far)
	self:_people(me)
end

function Hat:Oops(_what: string)
	self.heard += 1
	local at = self:_spot(self.a)
	self.shelf.Stage.Sound:Play("giggle", { at = at, pitch = 1.5 })
	self.shelf.Stage.Fx:Burst("stars", at + V(0, HIGH + 2, 0), { size = 0.7 })
	if self.thief.model then
		self.thief.model:Squash(0.35)
	end
end

function Hat:Feast(stars: number)
	local at = self:_spot(self.a) + V(0, 8, 0)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Buzz("medium")
end

function Hat:Destroy()
	self:_sweep()
	if self.points then
		self.points()
	end
	if self.worn then
		self.shelf.Kit:Drop(self.worn)
	end
	self.thief:Destroy()
	self.shelf.Kit:Drop(self.hill)
	self.shelf.Kit:Drop(self.man)
end

return Hat
