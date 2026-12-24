--# selene: allow(mixed_table)
--[[
	Actor: the Hill that is awake, from the gong until it sleeps again. It is drawn from the state alone (`see` = global.Hills.awake) and the
	server's time, so somebody who comes in the middle sees what everybody sees.

		Actor.new(ctx, bed, height) -> actor      height(x, z) -> studs: where feet stand
		actor:Step(dt, now, see, riders)         riders = { [user] = where the ribbon of this one begins }, who pulls
		actor:Fact(fact)                         what the server says has happened
		actor:Where() -> Vector3                 its middle now, for eyes and marks
		actor:Destroy()

	Lying it is a Bed (one skin, no bones), on its feet a Critter with the grass and trees of its back still on it; they change places in a
	cloud of dust as large as itself.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Hills = ReplicatedStorage.Systems.Hills
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(Hills.Config)
local Event = require(Hills.Event)
local Lie = require(Hills.Lie)
local Birds = require(script.Parent.Birds)
local Ribbons = require(script.Parent.Ribbons)
local Tufts = require(script.Parent.Tufts)
local Ways = require(script.Parent.Ways)

local Actor = {}
Actor.__index = Actor

local V, new = Vector3.new, CFrame.new
local sin, max, min, clamp = math.sin, math.max, math.min, math.clamp
local STUDS = { [0] = 2.4, 8, 26, 150 }
local GOLD = require(game:GetService("ReplicatedStorage").Content.Light).GOLD
function Actor.new(ctx: any, bed: any, height: (number, number) -> number): any
	local self = setmetatable({
		ctx = ctx,
		bed = bed,
		row = bed.row,
		height = height,
		stuff = Lands.ById[bed.row.land].stuff,
		way = Ways.new(ctx, bed.row, height),
		tufts = Tufts.new(ctx, bed),
		ribbons = Ribbons.new(workspace),
		done = {} :: { [string]: boolean }, -- what of the waking has been heard and seen
		size = 3,
		at = bed.root.Position,
		turn = math.rad(bed.row.turn),
		joy = 0,
		pets = {} :: { [number]: any },
	}, Actor)
	for form = 1, 4 do
		ctx.Critters.Preload(bed.row.line, form)
	end
	return self
end

function Actor:Where(): Vector3
	return self.at + V(0, STUDS[self.size] * 0.45, 0)
end

-- Once in each mood, however late one comes; what is long past is not made up for.
function Actor:_once(name: string, since: number, at: number, fn: () -> ())
	if since >= at and not self.done[name] then
		self.done[name] = true
		if since < at + 1.5 then
			fn()
		end
	end
end

function Actor:_dust(size: number, many: number, far: number)
	local Fx = self.ctx.Stage.Fx
	local mid = self.at
	for i = 1, many do
		local a = i / many * 6.283
		Fx:Burst(
			"smoke",
			mid + V(math.cos(a) * far, size * 0.3, sin(a) * far),
			{ size = size, ground = mid.Y }
		)
	end
end

function Actor:_pet(size: number): any
	if self.pet and self.petSize == size then
		return self.pet
	end
	local was = self.pet
	local studs = STUDS[size]
	local pet = self.ctx.Critters.New({
		line = self.row.line,
		form = size + 1,
		size = if was then STUDS[self.petSize] * 0.6 else studs,
		still = true,
		detail = "full",
	})
	self.pet, self.petSize = pet, size
	pet:Place(self:_stand())
	if was then
		was:Destroy()
		pet:Resize(studs, 0.34)
	end
	self:_unload()
	if size == 3 then
		for _, one in self.bed.form.load or {} do
			local thing = self.ctx.World.Kit:Get(one[1])
			thing.Parent = workspace
			if thing:IsA("Model") then
				thing:ScaleTo(one[5])
			else
				thing.Size *= one[5]
			end
			table.insert(self.load, {
				thing = thing,
				off = pet:Attach(
					thing,
					one[6] or "back",
					new(one[2], one[3], one[4])
						* CFrame.Angles(math.rad(-(one[8] or 0)), 0, math.rad(one[9] or 0))
						* CFrame.Angles(0, math.rad(one[7] or 0), 0)
				),
			})
		end
	end
	return pet
end

function Actor:_unload()
	for _, one in self.load or {} do
		one.off()
		one.thing:Destroy()
	end
	self.load = {}
end

function Actor:_away()
	self:_unload()
	if self.pet then
		self.pet:Destroy()
		self.pet = nil
	end
end

function Actor:_stand(): CFrame
	return new(self.at) * CFrame.Angles(0, self.turn + math.pi, 0)
end

-- ─── The gong ────────────────────────────────────────────────────────────────────────

-- 0 gong · 1.2 an ear lifts, birds · 2.4 one eye · 3 the other · 4.6 it gets up · 11.4 it lies there again, and it itches
function Actor:_wake(now: number, since: number)
	local ctx, bed = self.ctx, self.bed
	local Stage = ctx.Stage
	local up, down = Config.UP[1], Config.UP[2]
	self:_once("gong", since, 0, function()
		Stage.Sound:Play("hill.gong", { at = self.at })
		Stage.Fx:Wave(self.at + V(0, 2, 0), { size = 14, colour = GOLD })
	end)
	self:_once("birds", since, 1.2, function()
		self.birds = Birds.new(ctx, bed, now)
		Stage.Sound:Play("rustle", { at = self.at })
	end)
	-- One eye, and 0.6 s after it the other: each with a sound of its own.
	for i, at in { 2.4, 3 } do
		self:_once("eye" .. i, since, at, function()
			Stage.Sound:Play("giant.look", { at = self.at, pitch = 0.9 + 0.15 * i })
		end)
	end
	self:_once("rise", since, up - 1.1, function()
		Stage.Sound:Play("hill.rise", { at = self.at, stuff = self.stuff })
		ctx.Critters.Thump(self.at, 1)
	end)
	-- A little before they change places, and as large as itself: nobody sees the change.
	self:_once("cloud", since, up - 0.3, function()
		self:_dust(26, 9, 66)
	end)
	self:_once("stand", since, up, function()
		Stage.Camera:Shake(0.7, self.at)
		Stage.Ground:Jolt(self.at, 1)
	end)
	self:_once("lie", since, down - 0.3, function()
		self:_dust(26, 9, 66)
		Stage.Moment("land.giant", self.at, { size = 5 })
	end)
	if since < up or since >= down then
		self:_away()
		bed:Show(true)
		bed:Hole(false)
		local ear = clamp((since - 1.2) / 0.35, 0, 1)
		local twitch = if since < up
			then ear * (26 + 9 * sin(since * 14) * max(0, 1.8 - since))
			else 10 * sin(now * 5)
		local heave = clamp((since - (up - 1.6)) / 1.6, 0, 1)
		bed:Pose({
			now = now,
			face = if since > 3 then "awake" elseif since > 2.4 then "peek" else "asleep",
			up = if since < up
				then Lie.breath(now) * (1 - ear) + heave * heave * 15 + sin(now * 40) * heave * 0.8
				else 3 * sin((since - down) * 9) * math.exp(-(since - down) * 2.4),
			nod = if since < up then -11 * heave else 0,
			roll = heave * sin(now * 6) * 1.6 * (if since < up then 1 else 0),
			ear = { twitch, if since > 2.4 then twitch * 0.5 else 0 },
		})
	else
		bed:Show(false)
		bed:Hole(true)
		local pet = self:_pet(3)
		-- Out of its own dust, the ears first; and down into it again.
		local rose = 1 - (1 - clamp((since - up) / 0.55, 0, 1)) ^ 3
		local sinks = clamp((since - down + 0.4) / 0.4, 0, 1) ^ 2
		pet:Place(self:_stand() - V(0, 78 * (1 - rose) + 60 * sinks, 0))
		if now > (self.crumb or 0) then -- bits of the meadow fall off as long as it is up
			self.crumb = now + 0.7
			local a = now * 5
			ctx.Stage.Fx:Burst(
				if self.crumb % 2 < 1 then "petals" else "dust",
				self.at + V(math.cos(a) * 44, 84, sin(a) * 40),
				{ size = 3.4, ground = self.at.Y }
			)
		end
		self:_once("stretch", since, up + 0.1, function()
			pet:Do("stretch", { seconds = 2.2 })
		end)
		self:_once("shake", since, up + 2.6, function()
			pet:Do("shake", { seconds = 1.6 })
			self:_dust(5, 9, 60)
			Stage.Sound:Voice(self.row.line, "yawn", { kg = 4000, at = self.at })
		end)
		self:_once("look", since, up + 4.4, function()
			pet:LookAt(workspace.CurrentCamera.CFrame.Position)
			pet:Mood("happy")
		end)
	end
end

-- ─── Lying: it itches, it laughs ─────────────────────────────────────────────────────

function Actor:_lying(now: number, see: any)
	local bed = self.bed
	self:_away()
	bed:Show(true)
	bed:Hole(false)
	local laugh = see.mood == "laugh"
	if laugh then
		local beat = now * 7.5
		local more = 1 + see.pulled / 60
		bed:Pose({
			now = now,
			face = "asleep", -- it laughs so much that its eyes are shut
			up = math.abs(sin(beat)) * 3.4 * more,
			nod = -7 + 5 * sin(beat * 2),
			roll = sin(beat * 0.5) * 3 * more,
			ear = { 12 * sin(beat), 12 * sin(beat + 1) },
			paw1 = max(0, sin(beat)) * 9,
			paw2 = max(0, -sin(beat)) * 9,
		})
		if now > (self.ha or 0) then
			self.ha = now + 1.6
			self.ctx.Stage.Sound:Play("hill.laugh", { body = 3, at = self.at, stuff = self.stuff })
		end
	else
		-- It cannot reach the place: it squirms, and looks for somebody who can.
		local shakes = Event.shakes(self.row, see, now)
		local squirm = max(0, sin(now * 0.9)) ^ 2
		local open = see.spots
		self:_shakes(shakes, now)
		bed:Pose({
			now = now,
			face = if shakes > 0 then "asleep" elseif now % 5 < 0.18 then "peek" else "awake",
			up = Lie.breath(now) + squirm * sin(now * 13) * 0.9 + shakes * (3 + 2 * sin(now * 21)),
			roll = squirm * sin(now * 8) * 1.4 + shakes * 6.5 * sin(now * 19),
			nod = 3 * sin(now * 1.3),
			ear = {
				if open[1] and open[1] < 100 then 16 * sin(now * 17) * max(0, sin(now * 1.7)) else 0,
				4 * sin(now),
			},
		})
	end
	self.tufts:Step(if laugh then {} else see.spots, now)
end

-- Whoever is of plush holds on, and holds two others: the ones who are close to her.
function Actor:_held(mine: Vector3): boolean
	local Mount = self.ctx:Get("Mount")
	local dip = self.ctx.Store:Get("session.Mount.dip")
	if dip and dip.stuff == "plush" then
		return true
	end
	for id, row in self.ctx.Store:Get("global.Mount.riders") or {} do
		if row.stuff == "plush" and not row.foot then
			local user = tonumber(string.sub(id, 2))
			local body = user and Mount:Body(user)
			if user == self.ctx.Player.UserId then
				return true
			elseif body and body.place and (body.place.Position - mine).Magnitude < 12 then
				return true
			end
		end
	end
	return false
end

-- Like a wet dog: what is in its wool flies off, and whoever is not of plush.
function Actor:_shakes(hard: number, now: number)
	if hard <= 0 then
		self.shook = nil
		return
	end
	local Stage = self.ctx.Stage
	local size = STUDS[self.size]
	if not self.shook then
		self.shook = now
		Stage.Sound:Play("rustle", { at = self.at, body = self.size, pitch = 0.5 })
		Stage.Camera:Shake(0.1 + self.size * 0.1, self.at)
	end
	if now > (self.fluff or 0) then
		self.fluff = now + 0.3
		local a = now * 7
		Stage.Fx:Burst(
			"feathers",
			self.at + V(math.cos(a) * size * 0.3, size * 0.5, sin(a) * size * 0.3),
			{ size = 1 + self.size * 1.6, ground = self.at.Y }
		)
	end
	local Mount = self.ctx:Get("Mount")
	local mine = Mount and Mount:Place()
	-- One second to see it coming.
	if mine and now - self.shook > 1 and now > (self.flew or 0) then
		local out = (mine.Position - self.at) * V(1, 0, 1)
		local on = if self.size == 3
			then mine.Position.Y - self.at.Y > 10 and out.Magnitude < 130
			else out.Magnitude < size * 0.7 and Mount:Size() < self.size
		if on and not self:_held(mine.Position) then
			self.flew = now + 6
			out = if out.Magnitude > 1 then out.Unit else Vector3.xAxis
			Mount:Fling(54 + self.size * 6, out.X * 46, out.Z * 46)
			Stage.Buzz("heavy")
		end
	end
end

-- ─── On its feet: house, horse, kitten ───────────────────────────────────────────────

function Actor:_walk(dt: number, now: number, see: any)
	self.bed:Show(false)
	self.bed:Hole(true)
	self.tufts:Step({}, now)
	local leg = see.leg
	local x, z = Event.at(leg, now)
	local pet = self:_pet(see.size)
	local dx, dz = leg.x1 - leg.x0, leg.z1 - leg.z0
	local far = math.sqrt(dx * dx + dz * dz)
	local moving = far > 0.5 and now >= leg.at and now < leg.till
	local speed = if moving then far / (leg.till - leg.at) else 0
	if moving then
		local want = math.atan2(dx, dz)
		local off = (want - self.turn + math.pi) % (2 * math.pi) - math.pi
		self.turn += off * min(1, dt * 7)
	end
	local y = self.height(x, z)
	-- What the server says and what one sees: never a jump, always there within a third of a second.
	local goal = V(x, y, z)
	self.at = if (goal - self.at).Magnitude > 160 then goal else self.at:Lerp(goal, min(1, dt * 9))
	local place = self.way:Step(self:_stand(), now, see)
	if see.mood == "laugh" then
		local beat = now * (9 + (3 - see.size) * 3)
		place *= CFrame.Angles(0, 0, sin(beat) * 0.09) + V(0, math.abs(sin(beat)) * STUDS[see.size] * 0.06, 0)
		if now > (self.ha or 0) then
			self.ha = now + 1.1 + see.size * 0.2
			self.ctx.Stage.Sound:Play("hill.laugh", { body = see.size, at = self.at, stuff = self.stuff })
			pet:Do("tumble", { seconds = 1.4 })
		end
	end
	local shakes = Event.shakes(self.row, see, now)
	self:_shakes(shakes, now)
	if shakes > 0 and pet:Doing() == nil then
		pet:Do("shake", { seconds = 1.6 })
	end
	pet:Place(place)
	pet:Drive(speed)
	if moving and see.size > 0 and now > (self.puff or 0) then
		self.puff = now + 0.22
		self.ctx.Stage.Fx:Burst("dust", self.at, { size = see.size * 2.2, ground = self.at.Y })
	end
	if see.mood == "hide" and not moving and pet:Doing() == nil then
		pet:Do("sit", { seconds = 3 })
	elseif see.mood == "feast" and pet:Doing() == nil then
		pet:Do(if now % 9 < 5 then "shy" else "peek", { seconds = 2.4 })
	end
end

function Actor:_home(dt: number, now: number, see: any)
	local left = see.till - now
	self:_once("cloud", now, see.till - 2.4, function()
		self:_dust(26, 9, 66)
	end)
	if left > 2.1 then
		self:_walk(dt, now, see)
		return
	end
	self:_once("down", now, see.till - 2.1, function()
		self.ctx.Stage.Moment("land.giant", self.at, { size = 5 })
		self.ctx.Stage.Sound:Play("hill.sleep", { at = self.at })
	end)
	self.at = self.bed.root.Position
	self:_away()
	self.bed:Show(true)
	self.bed:Hole(false)
	local t = 2.1 - left
	self.bed:Pose({
		now = now,
		face = if left > 1.1 then "awake" elseif left > 0.5 then "peek" else "asleep",
		up = 5 * sin(t * 8) * math.exp(-t * 2.2) + Lie.breath(now) * min(1, t / 2),
		ear = { 14 * math.exp(-t), 14 * math.exp(-t) },
	})
end

function Actor:Step(dt: number, now: number, see: any, riders: { [any]: Vector3 })
	if see.mood ~= self.mood then
		self.mood, self.done, self.ha = see.mood, {}, 0
	end
	self.size = see.size
	if see.mood == "wake" then
		self.at = self.bed.root.Position
		self:_wake(now, now - see.at)
	elseif see.mood == "home" then
		self:_home(dt, now, see)
	elseif see.size == 3 then
		self.at = self.bed.root.Position
		self:_lying(now, see)
	else
		self:_walk(dt, now, see)
	end
	if self.birds and not self.birds:Step(now) then
		self.birds:Destroy()
		self.birds = nil
	end
	self.ribbons:Step(riders, self:Where(), see.size, now, see.mood == "feast")
end

function Actor:Fact(fact: any)
	local Stage = self.ctx.Stage
	if fact.what == "pop" then
		-- Everything it was hangs in the air for a moment as gold, then falls as dust on somebody very small.
		local was = STUDS[fact.size + 1]
		local mid = self.at + V(0, was * 0.4, 0)
		Stage.Fx:Burst("legendary", mid, { size = was / 14, colour = GOLD, ground = self.at.Y })
		Stage.Fx:Burst("poof", mid, { size = was / 9, ground = self.at.Y })
		Stage.Fx:Wave(self.at + V(0, 1, 0), { size = was / 10, colour = GOLD })
		Stage.Sound:Play("pop", { at = self.at, body = fact.size, pitch = 0.6 + (2 - fact.size) * 0.3 })
		Stage.Camera:Shake(0.2 + fact.size * 0.15, self.at)
	elseif fact.what == "bump" then
		Stage.Moment("land.heavy", self.at, { size = 2 })
		if self.pet then
			self.pet:Do("bump", { seconds = 0.8 })
			self.pet:Squash(0.5)
		end
	elseif fact.what == "found" and self.pet then
		self.pet:Do("jump", { seconds = 0.5, height = 5 })
		Stage.Sound:Voice(self.row.line, "surprised", { kg = 2, at = self.at })
	elseif fact.what == "grow" and self.pet then
		Stage.Sound:Play("grow", { at = self.at, body = fact.size })
	elseif fact.what == "given" then
		Stage.Fx:Burst("sparkle", self.at + V(0, 3, 0), { size = 3, colour = GOLD })
	elseif fact.what == "rain" and fact.key == self.row.key then
		-- It wrings out a cloud over its head: its own weather runs over the land.
		local coat, up = Coats.ById[fact.coat], self.at + V(0, 150, 0)
		Stage.Fx:Burst("poof", up, { size = 14, colour = coat.colour, ground = self.at.Y })
		Stage.Fx:Burst("sparkle", up, { size = 16, colour = coat.glow, ground = self.at.Y })
		Stage.Fx:Wave(self.at + V(0, 1, 0), { size = 20, colour = coat.colour })
		Stage.Sound:Voice(self.row.line, "happy", { kg = 4000, at = self.at })
		if self.pet then
			self.pet:Do("jump", { seconds = 0.8, height = 8 })
		end
	end
end

function Actor:Destroy()
	self:_away()
	self.bed:Hole(false)
	self.tufts:Destroy()
	self.ribbons:Destroy()
	self.way:Destroy()
	if self.birds then
		self.birds:Destroy()
	end
end

return Actor
