--[[
	Posy: what lives in her Hollow (shared/Bloom, Kit/bloom). Only a picture on each screen, and a vine one is thrown up on.

		Posy.new(cave) -> den        cave = client/Cave: frame, _put, lit (a flash on the picture)
		den:Step(now, at)            at = where I am, in the frame of the cave
		den:Destroy()

	- Where one walks flowers come up. Whoever runs in a circle has drawn a circle.
	- Eight great flowers sleep. Dib, a bee much too round for its wings, wakes one after the other; they fall asleep again by themselves.
	  Whoever touches one has woken it as well. When a kitten comes close Dib is glad and flies once round it.
	- The leaves of the vine throw one up, each to the next and a note higher, as far as the daisy in the tip of her ear. There hangs a bell:
	  whoever arrives rings it, and down there all flowers wake at once. Off the daisy one floats down past all the leaves.
]]

local Players = game:GetService("Players")

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Bloom = require(Hills.Bloom)
local Toss = require(Hills.Toss)
local Inside = require(script.Parent.Inside)

local Posy = {}
Posy.__index = Posy

local C, A = CFrame.new, CFrame.Angles
local sin, cos, clamp = math.sin, math.cos, math.clamp
local TAU = 2 * math.pi
local AWAY = C(0, -400, 0)
local EAR = Bloom.EAR
local AWAKE = 48 -- seconds until a flower is asleep again
local STEPS = 42 -- flowers behind one, then the first of them goes
local STRIDE = 3.3
local SEEDS = 14
local BEE = 1.2 -- its scale
local FAST = 17 -- studs a second

function Posy.new(cave: any): any
	local ctx, frame = cave.ctx, cave.frame
	local Life = ctx.World.Life
	local self = setmetatable({
		ctx = ctx,
		cave = cave,
		frame = frame,
		own = {},
		flowers = {},
		leaves = {},
		steps = {},
		seeds = {},
		step = 0,
		rung = -99,
		wave = nil,
	}, Posy)
	Bloom.down = false

	local function alive(name: string, at: CFrame, options: any?): any
		return Life:Add(cave:_put("bloom/" .. name, at, options), { far = 4000 })
	end
	self.breath = { alive("petals1", C()), alive("petals2", C()), alive("veins", C()) }
	for _, name in { "ear", "moss", "brook", "bridge", "vine" } do
		cave:_put("bloom/" .. name, C())
	end
	self.moon = cave:_put("bloom/moon", C(EAR.x, EAR.high - 3, EAR.z) * A(math.rad(90), 0, 0))
	self.bellAt = C(EAR.x + 4.5, EAR.high - 8, EAR.z)
	self.bell = cave:_put("bloom/bell", self.bellAt)

	local holder = Inside.holder(frame)
	table.insert(self.own, holder)
	self.ear = {
		Inside.lamp(holder, frame * Vector3.new(EAR.x, 100, EAR.z), 34, Color3.fromRGB(190, 190, 255)),
		Inside.lamp(holder, frame * Vector3.new(EAR.x, 62, EAR.z), 40, Color3.fromRGB(255, 170, 210)),
		Inside.lamp(holder, frame * Vector3.new(EAR.x, 26, EAR.z), 60, Color3.fromRGB(255, 205, 170)),
	}
	-- One shaft of light down through her ear, along the vine: it alone throws shadows.
	self.sun = Inside.beam(
		holder,
		frame * Vector3.new(EAR.x + 3, 56, EAR.z + 7),
		60,
		110,
		Color3.fromRGB(255, 236, 190)
	)
	self.ray = cave:_put("bloom/ray", C(EAR.x, 62, EAR.z))
	for i, deck in Bloom.decks do
		local at = C(deck.x, deck.y, deck.z) * A(0, math.rad(deck.turn), 0)
		self.leaves[i] = {
			thing = cave:_put(if deck.top then "bloom/crown" else "bloom/leaf", at),
			at = at,
			deck = deck,
			hit = -9,
		}
	end
	for i, row in Bloom.Lost do
		local at = C(row[2], Bloom.height(row[2], row[3]) - 0.1, row[3]) * A(0, math.rad(row[4]), 0)
		self.flowers[i] = {
			shut = alive(string.sub(row[1], 7), at, { scale = row[5] }),
			open = alive(string.sub(row[1], 7) .. "_open", AWAY, { scale = row[5] }),
			at = at,
			x = row[2],
			z = row[3],
			light = Inside.lamp(holder, frame * (at.Position + Vector3.new(0, 9, 0)), 26, Inside.warm),
			level = 0,
			changed = -9,
			awake = false,
		}
	end
	for _, row in Bloom.Small do
		cave:_put(
			row[1],
			C(row[2], Bloom.height(row[2], row[3]), row[3]) * A(0, math.rad(row[4]), 0),
			{ scale = row[5] }
		)
	end
	for _, row in Bloom.Crumbs do
		cave:_put(
			row[1],
			C(row[2], Bloom.height(row[2], row[3]) - 0.2, row[3]) * A(0, math.rad(row[4]), 0),
			{ scale = row[5] }
		)
	end
	for i = 1, STEPS do
		self.steps[i] = { thing = alive("sprout" .. i % 3 + 1, AWAY), since = -99, size = 0.8 + i % 4 * 0.2 }
	end
	for i = 1, SEEDS do
		self.seeds[i] = {
			thing = cave:_put("bloom/seed", AWAY, { scale = 0.9 + i % 3 * 0.25 }),
			share = i / SEEDS,
			a = i * 2.4,
			wide = 12 + i * 7 % 30,
		}
	end

	local home = Bloom.HOME
	local turn = math.rad(home.turn)
	cave:_put(
		"bloom/acorn",
		C(home.x, Bloom.height(home.x, home.z) - 0.3, home.z) * A(0, turn, 0),
		{ scale = home.scale }
	)
	self.dib = {
		body = alive("bee", AWAY, { scale = BEE }),
		glad = alive("bee_glad", AWAY, { scale = BEE }),
		wings = {
			cave:_put("bloom/wing", AWAY, { scale = BEE }),
			cave:_put("bloom/wing", AWAY, { scale = BEE }),
		},
		at = Vector3.new(home.x + sin(turn) * 10, 6, home.z + cos(turn) * 10),
		speed = Vector3.zero,
		yaw = turn,
		doing = "look",
		since = 0,
		met = -99,
	}
	return self
end

function Posy:_wake(one: any, quiet: boolean?)
	if one.level < 0.5 then
		local Stage = self.ctx.Stage
		local at = (self.frame * one.at * C(0, 8, 0)).Position
		if not quiet then
			Stage.Sound:Play("light", { at = at })
		end
		Stage.Fx:Burst("sparkle", at, { size = 2 })
		Stage.Fx:Burst("petals", at, { size = 1.5, ground = self.frame.Y })
	end
	one.level = 1
	local least = 1
	for _, other in self.flowers do
		least = math.min(least, other.level)
	end
	if least > 0.15 and self.now - (self.full or -99) > 20 then
		-- All of them: the petals open a crack, and it rains flowers.
		self.full, self.cave.lit = self.now, self.now
		self.ctx.Stage.Sound:Voice(self.cave.row.line, "purr", { kg = 4000, volume = 0.7 })
	end
end

function Posy:_flowers(now: number, dt: number, at: Vector3)
	for i, one in self.flowers do
		one.level = math.max(0, one.level - dt / AWAKE)
		if one.level < 0.95 and at.Y < 14 and (at.X - one.x) ^ 2 + (at.Z - one.z) ^ 2 < 6.5 * 6.5 then
			self:_wake(one)
		end
		local awake = one.level > 0.04
		if awake ~= one.awake then
			one.awake, one.changed = awake, now
			one.shut:Move(if awake then AWAY else self.frame * one.at)
			one.open:Move(if awake then self.frame * one.at else AWAY)
		end
		-- It pops open and goes on dancing a little; asleep it breathes.
		local s = now - one.changed
		local spring = math.exp(-s * 4) * sin(s * 17) * 0.24
		if awake then
			local dance = 0.035 * sin(now * 4.2 + i)
			local tall = 1 + spring + dance
			one.open:Stretch(Vector3.new(1 / math.sqrt(tall), tall, 1 / math.sqrt(tall)))
		else
			local tall = 1 + spring + 0.025 * sin(now * 1.4 + i * 1.7)
			one.shut:Stretch(Vector3.new(1, tall, 1))
		end
		local bright = math.min(1, one.level * 3)
		one.light.Enabled = bright > 0.03
		one.light.Brightness = 1.6 * bright * (1 + 0.08 * sin(now * 4.2 + i))
	end
end

-- Flowers where she has stepped.
function Posy:_trail(now: number, at: Vector3)
	local ground = Bloom.height(at.X, at.Z)
	local last = self.last
	if at.Y < ground + 0.6 and (not last or (last - at).Magnitude > STRIDE) then
		self.last = at
		if Bloom.brook(at.X, at.Z) < 2.4 and ground < 1.2 then
			local spot = (self.frame * C(at.X, 1, at.Z)).Position
			self.ctx.Stage.Fx:Burst("splash", spot, { size = 1.2, ground = spot.Y })
		else
			self.step = self.step % STEPS + 1
			local one = self.steps[self.step]
			local side = if self.step % 2 == 0 then 1 else -1
			local look = if last then at - last else Vector3.zAxis
			local long = math.max(0.01, look.Magnitude)
			local x, z = at.X + look.Z / long * side * 1.1, at.Z - look.X / long * side * 1.1
			one.since = now
			one.thing:Move(self.frame * C(x, Bloom.height(x, z) - 0.1, z) * A(0, self.step * 2.4, 0))
		end
	end
	for i, one in self.steps do
		local s = now - one.since
		-- It is gone before its turn comes again.
		local left = (i - self.step - 1) % STEPS
		local up = clamp(s / 0.35, 0, 1)
		local tall = one.size
			* (up + 0.35 * math.exp(-s * 5) * sin(math.min(s, 3) * 15))
			* clamp((left + 1) / 5, 0.05, 1)
		if s < 4 or left < 5 then
			one.thing:Stretch(Vector3.one * math.max(0.03, tall))
		end
	end
end

function Posy:_dib(now: number, dt: number, at: Vector3)
	local one, Stage = self.dib, self.ctx.Stage
	local s = now - one.since
	local function begin(what: string)
		one.doing, one.since = what, now
		s = 0
	end
	local near = (at - one.at).Magnitude
	if one.doing ~= "glad" and near < 12 and now - one.met > 18 then
		one.met = now
		begin("glad")
		Stage.Sound:Play("squeak", { at = (self.frame * C(one.at)).Position, pitch = 1.3, volume = 0.7 })
	end
	if one.doing == "look" then
		local best, least = nil, 0.45
		for _, flower in self.flowers do
			local worth = flower.level + (Vector3.new(flower.x, 0, flower.z) - one.at).Magnitude / 300
			if worth < least then
				best, least = flower, worth
			end
		end
		if best and s > 0.8 then
			one.goal = best
			begin("fly")
		end
	end
	local want = one.at
	if one.doing == "fly" then
		local goal = one.goal
		want = Vector3.new(goal.x, 13, goal.z) + self:_front(goal) * 2
		-- Round the vine, not through it.
		local way = want - one.at
		local past = Vector3.new(EAR.x, one.at.Y, EAR.z) - one.at
		if past.Magnitude < 16 and past:Dot(way) > 0 then
			want -= past.Unit * (20 - past.Magnitude) - Vector3.new(-past.Z, 0, past.X).Unit * 14
		end
		if Vector3.new(goal.x - one.at.X, 0, goal.z - one.at.Z).Magnitude < 5 then
			begin("pour")
		end
	elseif one.doing == "pour" then
		want = Vector3.new(one.goal.x, 12.5, one.goal.z) + self:_front(one.goal) * 2
		if s > 0.7 and one.goal.level < 0.5 then
			self:_wake(one.goal)
		elseif s > 1.6 then
			begin("look")
		end
	elseif one.doing == "glad" then
		local a = s * 3.2
		want = at + Vector3.new(cos(a) * 5, 4.5, sin(a) * 5)
		if s > 3 then
			begin("look")
		end
	end
	-- Heavy: it swings, sinks and buzzes itself up again.
	local pull = (want - one.at) * 3.2 - one.speed * 2.6
	one.speed += pull * dt
	if one.speed.Magnitude > FAST then
		one.speed = one.speed.Unit * FAST
	end
	one.at += one.speed * dt
	local flat = Vector3.new(one.speed.X, 0, one.speed.Z)
	local look = if one.doing == "glad"
		then math.atan2(at.X - one.at.X, at.Z - one.at.Z)
		elseif flat.Magnitude > 2 then math.atan2(flat.X, flat.Z)
		else one.yaw
	one.yaw += ((look - one.yaw + math.pi) % TAU - math.pi) * math.min(1, dt * 7)
	local sink = 0.7 * sin(now * 2.3) + 0.25 * sin(now * 5.1)
	local tilt = clamp(flat.Magnitude / FAST, 0, 1) * 0.35
		+ (if one.doing == "pour" then 0.5 * sin(math.min(s, 1.4) / 1.4 * math.pi) else 0)
	local place = self.frame
		* C(one.at + Vector3.new(0, sink, 0))
		* A(0, one.yaw, 0)
		* A(tilt, 0, 0.1 * sin(now * 3.1))
	local glad = one.doing == "glad"
	one.body:Move(if glad then AWAY else place)
	one.glad:Move(if glad then place else AWAY)
	local flap = 0.35 + 0.75 * sin(now * 46)
	for i, wing in one.wings do
		local side = if i == 1 then 1 else -1
		wing:PivotTo(
			place
				* C(side * 0.9 * BEE, 1.2 * BEE, -0.1)
				* A(0, if side == 1 then 0 else math.pi, 0)
				* A(0, 0, flap)
		)
	end
end

function Posy:_front(flower: any): Vector3
	return (flower.at.Rotation * C(0, 0, 1)).Position
end

function Posy:_vine(now: number, at: Vector3)
	local Mount, Stage = self.ctx:Get("Mount"), self.ctx.Stage
	local top = Bloom.decks[#Bloom.decks]
	if Bloom.down and at.Y < 4 then
		Bloom.down = false
	end
	for i, one in self.leaves do
		local deck = one.deck
		if
			not Bloom.down
			and math.abs(at.Y - deck.y) < 1
			and (at.X - deck.x) ^ 2 + (at.Z - deck.z) ^ 2 < deck.r * deck.r
			and at.Y <= (self.high or 999) + 0.05 -- coming down on it, not through it
		then
			if deck.top then
				if now - self.rung > 9 then
					self:_ring(now, i)
				end
				self.on = true
			elseif now - one.hit > 0.4 then
				one.hit = now
				local next_ = Bloom.decks[i + 1]
				local size = math.min(Mount:Size(), 1)
				local way = self.frame:VectorToWorldSpace(Vector3.new(next_.x - at.X, 0, next_.z - at.Z))
				local vx, vz = Toss(size, way.X, way.Z, next_.y - at.Y, Bloom.UP, 60)
				local seen = Mount:Seen(Players.LocalPlayer.UserId)
				local v = seen and seen.velocity or Vector3.zero
				Mount:Fling(Bloom.UP, vx - v.X, vz - v.Z)
				local spot = (self.frame * one.at).Position
				Stage.Sound:Play("bounce", { at = spot, pitch = 1 + i * 0.05 })
				Stage.Sound:Note(i, {})
				Stage.Fx:Burst("sparkle", spot, { size = 1.6 })
			end
		end
		local s = now - one.hit
		local press = if s < 1.6 then cos(s * 15) * math.exp(-s * 4) else 0
		one.thing:PivotTo(
			self.frame
				* one.at
				* C(0, -press * 1.1, 0)
				* A(press * 0.22 + 0.025 * sin(now * 1.3 + i), 0, 0.03 * sin(now * 1.1 + i * 2))
		)
	end
	if self.on and at.Y < top.y - 1.5 then
		self.on, Bloom.down = nil, true
	end
	self.high = at.Y
	local s = now - self.rung
	local swing = if s < 4 then sin(s * 9) * math.exp(-s * 0.9) * 0.6 else 0.05 * sin(now * 1.7)
	self.bell:PivotTo(self.frame * self.bellAt * A(0, 0, swing))
end

function Posy:_ring(now: number, note: number)
	local Stage = self.ctx.Stage
	self.rung, self.wave = now, 0
	local at = (self.frame * self.bellAt).Position
	Stage.Sound:Play("star", { at = at })
	Stage.Sound:Note(note, {})
	Stage.Fx:Burst("sparkle", at, { size = 4 })
	Stage.Buzz("medium")
end

function Posy:Step(now: number, at: Vector3)
	local Stage = self.ctx.Stage
	local dt = clamp(now - (self.now or now), 0, 0.1)
	self.now = now
	-- The flower she is breathes, and stands open a crack for a while when all of them are awake.
	local open = clamp(1 - (now - (self.full or -99)) / 9, 0, 1)
	local air = 0.5 + 0.5 * sin(now * TAU / 6.5)
	local size = Vector3.new(1 + 0.014 * air + 0.05 * open, 1 + 0.01 * air, 1 + 0.014 * air + 0.05 * open)
	for _, one in self.breath do
		one:Stretch(size)
	end
	self.ear[1].Brightness = 1.5 + 0.2 * sin(now * 1.1)
	self.ear[2].Brightness = 1.3
	self.ear[3].Brightness = 0.55 + 0.15 * air + 1.8 * open
	self.sun.Brightness = 5 + 0.6 * air + 2 * open
	if open > 0 and now > (self.rain or 0) then
		self.rain = now + 0.35
		local a = now * 5.3
		local spot = self.frame * Vector3.new(cos(a) * 30 * open, 24, sin(a) * 30 * open)
		Stage.Fx:Burst("petals", spot, { size = 3, ground = self.frame.Y })
	end
	if self.wave then -- from the vine outwards
		self.wave += dt * 30
		local all = true
		for _, one in self.flowers do
			local far = math.sqrt((one.x - EAR.x) ^ 2 + (one.z - EAR.z) ^ 2)
			if far > self.wave then
				all = false
			elseif one.level < 0.95 then
				self:_wake(one)
				one.level = 1
			end
		end
		if all then
			self.wave = nil
		end
	end
	self:_flowers(now, dt, at)
	self:_trail(now, at)
	self:_dib(now, dt, at)
	self:_vine(now, at)
	for i, one in self.seeds do
		one.share = (one.share + dt * 0.028) % 1
		-- Most sail through the garden, some up her ear.
		local up = i % 3 == 0
		local y = if up then 6 + 98 * one.share else 5 + 24 * one.share + 2 * sin(now * 0.6 + i)
		local far = if up then 6 + 2.5 * sin(now * 0.5 + i) else one.wide + 6 * sin(now * 0.3 + i)
		local a = one.a + now * (if up then 0.5 else 0.12)
		local x, z = cos(a) * far, sin(a) * far
		if up then
			x, z = EAR.x + x, EAR.z + z
		end
		one.thing:PivotTo(
			self.frame * C(x, y, z) * A(0.25 * sin(now * 1.2 + i), now * 0.4 + i, 0.25 * sin(now + i))
		)
	end
end

function Posy:Destroy()
	Bloom.down = false
	for _, part in self.own do
		part:Destroy()
	end
	table.clear(self.own)
end

return Posy
