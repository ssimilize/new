--[[
	Minute: the first forty seconds of the game, played, not shown (lands/toon.md 8).

		wake    0 to 3 s     you sit in the fur of something. The picture goes back and back: a cat as tall as a hill, a castle on
		                     her back. Then it swings round behind her
		ride    to about 25  yours: the stick turns her. Geese and bales fly, the lake splashes, a duck sits on her nose
		thief   5 s          a small man on a large vacuum. Shloop: the mill, far away, pop, pop, pop. He coughs, the washing swells.
		                     Then the mouth of the hose turns to you
		pull    4 to 7 s     yours: pull back and it takes longer. Pop: a house. Pop: a horse. Pop: a kitten
		sneeze  2.3 s        she lies in your hands and sneezes. One light comes out
		flight  2.6 s        the bag carries him off over the bridge; it leaks, and what it loses lies there like a path

		local minute = Minute.new(ctx, parent, mill, done)       done(): seen or skipped; the server may have her now
		minute:Step(dt)       every frame, until minute:Over(): the last of him is out of sight
		minute:Skip()         for those who know it
		minute.Phase          one of the words above, or "over"
		minute:Handover()     the real ones are there: rider and kitten of the film go
		minute.Dropped        fn(n, ground): a drop of gold lies there
		minute:Destroy()

	Nothing here waits for the server or for another system: without a body she is an egg that breathes, without a recipe a thing
	is plain, and it goes on. Only this player sees it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Story
local Config = require(Shared.Config)
local Ride = require(Shared.Ride)
local Rules = require(Shared.Rules)

local Flock = require(script.Flock)
local Most = require(script.Most)
local Rider = require(script.Rider)
local Steer = require(script.Steer)
local Thing = require(script.Thing)

local Minute = {}
Minute.__index = Minute

local LINE = "staticat"
local WAKE = 3
local EYE =
	{ far = { 7.5, 23, 62, 165 }, up = { 0.95, 1.05, 0.95, 0.9 }, fov = { 60, 62, 60, 58 }, pitch = 16 } -- as Mount films
local CLOSE = 9 -- studs from him in the first picture
-- From which side, in radians from behind: first both faces, and later a little from the side, or her castle hides her head and him.
local FRONT, SIDE, SWING, SWUNG = 2.55, 0.5, 1.3, 3.7 -- the last two: seconds of the film
local POPS = { 1.3, 2.5, 3.6 } -- of the pull
local THIEF, SNEEZE, AWAY = 5.2, 2.3, 2.6 -- seconds without hands: 5.2, then 4.9 at the end
local GOLD = Color3.fromRGB(255, 205, 60)

local rad, sin, cos, exp, clamp, max, min =
	math.rad, math.sin, math.cos, math.exp, math.clamp, math.max, math.min
local V = Vector3.new

local function smooth(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

local function studs(size: number): number
	return Big.SIZES[size + 1].studs
end

-- ─── Who and what is there ───────────────────────────────────────────────────────────

-- Beside her way: share of it, studs to the right, kind, scale.
local BESIDE = {
	{ 0.05, 20, "goose" },
	{ 0.06, -26, "bale" },
	{ 0.09, 34, "sheep" },
	{ 0.1, -14, "goose" },
	{ 0.13, 12, "bale", 1.3 },
	{ 0.15, -36, "flower", 1.4 },
	{ 0.16, 30, "flower", 1.2 },
	{ 0.17, -10, "snail", 1.4 },
	{ 0.19, 24, "goose" },
	{ 0.2, -30, "bale" },
	{ 0.22, 6, "bale" },
	{ 0.24, -18, "sheep" },
	{ 0.26, 26, "bale", 1.3 },
	{ 0.62, -14, "goose" },
	{ 0.64, 22, "goose" },
	{ 0.66, -30, "bale" },
	{ 0.69, 10, "sheep" },
	{ 0.72, -22, "flower", 1.5 },
	{ 0.74, 28, "bale", 1.3 },
	{ 0.78, -8, "goose" },
	{ 0.8, 18, "snail", 1.5 },
	{ 0.84, -26, "flower", 1.3 },
	{ 0.87, 30, "goose" },
	{ 0.91, -30, "bale" },
}
-- Around the Baron, for the wind to take: x, z in studs from the last place of the way.
local AROUND = {
	{ -40, 34, "goose" },
	{ -26, -44, "bale" },
	{ -70, 26, "bale" },
	{ 22, 30, "goose" },
	{ -56, -34, "duck" },
	{ 10, -34, "sheep" },
	{ -84, 40, "goose" },
}

local function rows(): { any }
	local list = {}
	for _, row in BESIDE do
		local x, z, yaw = Ride.at(row[1])
		table.insert(
			list,
			{ x = x + cos(yaw) * row[2], z = z - sin(yaw) * row[2], kind = row[3], scale = row[4] }
		)
	end
	local last = Config.WAY[#Config.WAY]
	for _, row in AROUND do
		table.insert(list, { x = last.x + row[1], z = last.z + row[2], kind = row[3] })
	end
	return list
end

function Minute.new(ctx: any, parent: Instance, mill: any, done: () -> ()): any
	local self = setmetatable({
		ctx = ctx,
		parent = parent,
		done = done,
		Phase = "wake",
		time = 0, -- of the phase
		cues = {},
		balls = {},
		size = 3,
		far = EYE.far[4],
		tall = studs(3),
		pulled = 0,
		wet = 0,
		flown = 0, -- seconds the thief is on his way home
		foot = 1,
		fall = nil,
	}, Minute) :: any
	local Land, Stage = ctx:Get("Land"), ctx.Stage
	function self.height(x: number, z: number): number
		return if Land then max(0, Land:Height(x, z)) else 0
	end
	local me = Ride.new()
	self.me = me
	self.y = self.height(me.x, me.z)
	self.yaw = me.yaw

	ctx.World.Kit:Expect(Most.THINGS, 60)
	for form = 1, 4 do
		ctx.Critters.Preload(LINE, form)
	end
	self.mama = self:_body(3)
	self.rider = Rider.new(ctx, parent)
	self.rider:Pose("sit")
	self.flock = Flock.new(ctx, parent, rows(), self.height)
	self.mill = mill
	mill:Set(1)
	mill.pants.x = 0
	self.most = Most.new(ctx, parent)
	local at = Config.BARON
	self.baron = V(at.x, self.height(at.x, at.z), at.z)
	local grass = Config.SNEEZE
	grass = V(grass.x, self.height(grass.x, grass.z), grass.z)
	self.lap = CFrame.lookAt(grass, V(self.baron.X, grass.Y, self.baron.Z)) -- where he will sit
	self:_seat(0)
	local Mount = ctx:Get("Mount")
	if Mount then
		Mount:Take("film")
		local feet =
			CFrame.new(Config.SNEEZE.x, self.height(Config.SNEEZE.x, Config.SNEEZE.z), Config.SNEEZE.z)
		Mount:Carry({ hero = feet, body = feet * CFrame.new(0, -400, 0), pose = "sit" })
	end

	self.light = Stage.Light:Push("morning", nil, 0)
	Stage.Band:Energy(0.5)
	local hud = ctx:Get("Hud")
	if hud and hud.Quiet then
		hud:Quiet("film", true)
	end
	self.camera = Stage.Camera:Take({
		name = "FirstMinute",
		priority = 60,
		blend = 0,
		step = function(dt)
			return self:_film(dt)
		end,
	})
	return self
end

function Minute:_body(size: number): any
	return self.ctx.Critters.New({
		line = LINE,
		form = size + 1,
		size = studs(size),
		own = true,
		detail = "full",
		still = true,
		parent = self.parent,
	})
end

-- ─── Small helpers ───────────────────────────────────────────────────────────────────

function Minute:_go(phase: string)
	self.Phase, self.time = phase, 0
	table.clear(self.cues)
end

-- Once in this phase, when its clock has passed `at`.
function Minute:_at(at: number, name: string, fn: () -> ())
	if self.time >= at and not self.cues[name] then
		self.cues[name] = true
		fn()
	end
end

function Minute:_play(name: string, options: any?)
	self.ctx.Stage.Sound:Play(name, options)
end

-- Something golden flies from here to there and is swallowed: Big on its way.
function Minute:_ball(
	from: Vector3,
	to: () -> Vector3,
	seconds: number,
	scale: number,
	arc: number,
	there: (() -> ())?
)
	local thing = Thing.new(self.ctx.World.Kit, "toon/most_drop", self.parent)
	table.insert(self.balls, {
		thing = thing,
		from = from,
		to = to,
		long = seconds,
		t = 0,
		scale = scale,
		arc = arc,
		there = there,
	})
end

function Minute:_rollBalls(dt: number)
	for i = #self.balls, 1, -1 do
		local ball = self.balls[i]
		ball.t += dt / ball.long
		local k = min(1, ball.t)
		local goal = ball.to()
		local e = k * k * (1.6 - 0.6 * k)
		local at = ball.from:Lerp(goal, e) + V(0, sin(k * math.pi) * ball.arc, 0)
		local way = at - (ball.last or ball.from)
		ball.last = at
		local fast = clamp(way.Magnitude / max(dt, 1e-3) / 400, 0, 0.9)
		local look = if way.Magnitude > 0.01
			then CFrame.lookAlong(at, way) * CFrame.Angles(rad(-90), 0, 0)
			else CFrame.new(at)
		ball.thing:At(look, ball.scale * (1 - 0.55 * e), V(1 - fast * 0.3, 1 + fast, 1 - fast * 0.3))
		if k >= 1 then
			self.ctx.Stage.Fx:Burst("stars", at, { colour = GOLD, size = ball.scale * 0.8 })
			ball.thing:Destroy()
			table.remove(self.balls, i)
			if ball.there then
				ball.there()
			end
		end
	end
end

-- ─── She and he ──────────────────────────────────────────────────────────────────────

-- She stands on her mean ground and carries him; after a pop he falls until he sits again.
function Minute:_stand(x: number, z: number, yaw: number, dt: number, lean: number?)
	local reach = self.tall * 0.2
	local y = (
		self.height(x + reach, z)
		+ self.height(x - reach, z)
		+ self.height(x, z + reach)
		+ self.height(x, z - reach)
	) / 4
	self.y += (y - self.y) * (1 - exp(-dt * (if self.size == 3 then 5 else 18)))
	self.at = V(x, self.y, z)
	self.mama:Place(CFrame.new(self.at) * CFrame.Angles(rad(lean or 0), yaw, 0))
end

function Minute:_head(): CFrame
	return self.mama.place * self.mama:Local("head")
end

function Minute:_seat(dt: number)
	if not self.at then
		self:_stand(self.me.x, self.me.z, self.me.yaw, 1)
	end
	local head = self:_head()
	local tall = self.mama.height or self.tall
	local seat = head.Position + V(0, tall * 0.012, 0)
	local fall = self.fall
	if fall then
		fall.speed -= 190 * dt
		fall.y += fall.speed * dt
		local k = 1 - exp(-dt * 9)
		fall.x += (seat.X - fall.x) * k
		fall.z += (seat.Z - fall.z) * k
		if fall.y <= seat.Y then
			self.fall = nil
			self.rider:Pose("sit")
			self.mama:Squash(0.35)
		else
			seat = V(fall.x, fall.y, fall.z)
		end
	end
	self.sits = seat
	local yaw = if self.Phase == "pull" or self.Phase == "thief" then self.yaw else self.me.yaw
	self.rider:Place(
		CFrame.new(seat) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, sin(self.time * 3.1) * 0.03)
	)
end

-- Pop: the same cat, one body smaller, where the dent of that size will be.
function Minute:_pop(size: number)
	local Stage = self.ctx.Stage
	local was = self.size
	local feet = self.at
	local middle = feet + V(0, self.tall * 0.55, 0)
	self:_ball(
		middle,
		function()
			return self.most:At("mouth").Position
		end,
		0.42,
		2 + was * 1.6,
		8,
		function()
			self.most:Fill(({ [2] = 0.72, [1] = 0.86, [0] = 1 })[size])
		end
	)
	Stage.Freeze(0.05)
	Stage.Fx:Burst("smoke", middle, { size = 2 + was * 4 })
	Stage.Moment("size", feet, { body = size, was = was, stuff = "ink", line = LINE })
	Stage.Ground:Print(self.mama.place, self.tall * 0.36, { craft = "toon" })
	self.flock:Stamp(feet.X, feet.Z, 50 + was * 14)
	local old = self.mama
	local place = old.place
	self.fall = { x = self.sits.X, y = self.sits.Y, z = self.sits.Z, speed = 16 }
	self.rider:Pose("fall")
	old:Destroy()
	self.size, self.tall = size, studs(size)
	self.mama = self.next and self.next[size] or self:_body(size)
	if self.next then
		self.next[size] = nil
	end
	self.mama:Place(place)
	self.mama:Resize(min(studs(was) * 0.5, self.tall * 1.9), 0)
	self.mama:Resize(self.tall, 0.3)
	self.mama:Mood("scared")
	self.mama:Squash(-0.5)
end

-- ─── The phases ──────────────────────────────────────────────────────────────────────

function Minute:_wake(dt: number)
	local me = self.me
	Ride.step(me, 0, 0, dt)
	self:_walk(dt)
	self:_at(0, "you", function()
		self.rider:Face("sparkle")
	end)
	self:_at(0.7, "purr", function()
		self.ctx.Stage.Sound:Voice(LINE, "happy", { body = 3, at = self:_head().Position })
	end)
	if self.time >= WAKE then
		self:_go("ride")
		self.ctx.Stage.Band:Energy(0.85)
	end
end

function Minute:_walk(dt: number)
	local me = self.me
	self:_stand(me.x, me.z, me.yaw, dt, 0)
	self.mama:Drive(me.speed, me.turn)
	self.yaw = me.yaw
	-- The lake: every foot throws a wall of water, and somebody takes a seat on her nose.
	local ground = if self.ctx:Get("Land") then self.ctx:Get("Land"):Height(me.x, me.z) else 9
	if ground < 1.5 then
		self.wet -= dt
		if self.wet <= 0 then
			self.wet = 0.26
			self.foot = -self.foot
			local way = V(-sin(me.yaw), 0, -cos(me.yaw))
			local side = V(cos(me.yaw), 0, -sin(me.yaw)) * self.foot * 14
			local at = V(me.x, 1, me.z) + way * 26 + side
			self.ctx.Stage.Fx:Burst("splash", at, { size = 13, colour = Color3.fromRGB(120, 214, 255) })
			self:_play("splash", { at = at, pitch = 0.6, volume = 1 })
		end
		if not self.duck then
			self.duck = Thing.new(self.ctx.World.Kit, "toon/duck", self.parent)
			self.ducked = 0
			self:_play("squeak", { at = self:_head().Position, pitch = 1.5 })
		end
	end
end

function Minute:_duckStep(dt: number)
	if not self.duck then
		return
	end
	self.ducked += dt
	if self.leaves then
		self.leaves += dt
		local k = self.leaves
		local at = self.duckAt * CFrame.new(sin(k * 5) * 4, k * 26, -k * 30)
		self.duck:At(at * CFrame.Angles(rad(-20), k * 2, 0), 1.9)
		if k > 3 then
			self.duck:Destroy()
			self.duck = nil
		end
		return
	end
	-- It drops out of the splash onto her nose and stays there, whatever she does.
	local nose = self.mama.place
		* self.mama:Local("mouth")
		* CFrame.new(0, self.tall * 0.075, self.tall * 0.02)
	local drop = max(0, 1 - self.ducked / 0.5) ^ 2 * 40
	self.duckAt = CFrame.new(nose.Position + V(0, drop, 0))
		* CFrame.Angles(0, self.yaw + math.pi + sin(self.ducked * 0.9) * 0.4, 0)
	local land = max(0, 1 - math.abs(self.ducked - 0.6) * 4)
	self.duck:At(self.duckAt, 1.9, V(1 + land * 0.2, 1 - land * 0.3, 1 + land * 0.2))
end

function Minute:_rides(dt: number)
	-- Filmed from the side, "forward" on the stick still means where she goes.
	local x, z = Steer.read(self.ctx, self:_side(WAKE + self.time))
	local arrived = Ride.step(self.me, x, z, dt)
	self:_walk(dt)
	-- He sees her first: a dot with a hat that stops what it is doing.
	if self.me.share > 0.8 then
		self.most:Look(self:_head().Position)
	end
	if arrived then
		self:_go("thief")
		self.from = { x = self.me.x, z = self.me.z, yaw = self.me.yaw }
		-- Her smaller bodies are made while nobody looks at her.
		self.next = {}
		for size = 0, 2 do
			local body = self:_body(size)
			body:Place(CFrame.new(self.baron + V(0, -400, 0)))
			self.next[size] = body
		end
	end
end

function Minute:_thief(dt: number)
	local most, mill, Stage = self.most, self.mill, self.ctx.Stage
	local dent = Config.DENTS[1]
	local k = smooth(self.time / 0.9)
	local x, z = self.from.x + (dent.x - self.from.x) * k, self.from.z + (dent.z - self.from.z) * k
	local to = math.atan2(-(self.baron.X - x), -(self.baron.Z - z))
	local turn = (to - self.from.yaw + math.pi) % (2 * math.pi) - math.pi
	self.yaw = self.from.yaw + turn * smooth(self.time / 1.2)
	self:_stand(x, z, self.yaw, dt)
	self.mama:Drive(if self.time < 0.9 then 14 else 0, 0)

	self:_at(0, "oh", function()
		most:Mood("oh")
		Stage.Band:Energy(0.2)
		self:_play("honk", { at = self.baron, pitch = 1.4 })
	end)
	self:_at(0.75, "greedy", function()
		most:Mood("greedy")
		most:Aim(mill:Hub())
		most:Look(mill:Hub())
	end)
	self:_at(1.25, "suck", function()
		most:Suck(1)
		self.wind = Stage.Sound:Loop("wind", { volume = 0.5 })
	end)
	-- Far away, on its hill.
	for i, at in { 1.75, 2.2, 2.65 } do
		self:_at(at, "mill" .. i, function()
			local hub = mill:Hub()
			mill:Go(({ 0.42, 0.13, 0 })[i], 0.3)
			self:_play("size", { body = 3 - i, was = 4 - i, stuff = "ink" })
			Stage.Fx:Burst("smoke", hub, { size = 16 - i * 4 })
			self:_ball(
				hub,
				function()
					return most:At("mouth").Position
				end,
				0.5,
				9 - i * 1.5,
				40,
				function()
					most:Fill(({ 0.18, 0.36, 0.55 })[i])
				end
			)
		end)
	end
	-- Full. It coughs, and the washing gets it all.
	self:_at(3.35, "cough", function()
		most:Suck(0)
		most:Mood("oh")
		most:Fill(0.75)
		self:_play("sneeze", { at = self.baron, pitch = 0.6 })
		self:_ball(
			most:At("leak").Position,
			function()
				return mill:Cloth()
			end,
			0.6,
			7,
			150,
			function()
				mill:Pants(1, 0.5)
				self:_play("size", { body = 3, was = 0, stuff = "ink" })
				most:Fill(0.5)
			end
		)
	end)
	self:_at(4.35, "you", function()
		most:Mood("greedy")
		most:Aim(self:_head().Position)
		most:Look(self:_head().Position)
		self.mama:LookAt(self.baron)
		self.mama:Mood("scared")
	end)
	if self.time >= THIEF then
		self:_go("pull")
		most:Suck(1)
		Stage.Fx:Lines(0.5)
		self.ctx.Stage.Band:Energy(0.6)
	end
end

function Minute:_pull(dt: number)
	local most = self.most
	-- Pull away from him and it takes longer. It is of no use, but one has fought.
	local x, z = Steer.read(self.ctx)
	local off = self.at - self.baron
	off = V(off.X, 0, off.Z).Unit
	local against = clamp(x * off.X + z * off.Z, 0, 1)
	self.brace = (self.brace or 0) + (against - (self.brace or 0)) * (1 - exp(-dt * 8))
	self.pulled += dt * (1 - 0.45 * self.brace)

	local n = 4 - self.size -- the dent she stands in: 1 for the hill
	local a, b = Config.DENTS[n], Config.DENTS[min(4, n + 1)]
	local from, to = POPS[n - 1] or 0, POPS[n]
	local k = if to then clamp((self.pulled - from) / (to - from), 0, 1) ^ 2 else 1
	local slip = if self.size == 0 then 1 else k * 0.8
	local px, pz = a.x + (b.x - a.x) * slip, a.z + (b.z - a.z) * slip
	px += off.X * self.brace * self.tall * 0.05
	pz += off.Z * self.brace * self.tall * 0.05
	self:_stand(px, pz, self.yaw, dt, 7 * k - 9 * self.brace + sin(self.time * 31) * k * 1.2)
	self.mama:Drive(-8 * (0.5 + k), 0)
	self.mama:Squash(-0.18 - 0.3 * k)
	self.flock:Pull(most:At("mouth").Position, clamp(self.time / 1.5, 0, 1))
	most:Aim(self:_head().Position)

	for i, at in POPS do
		if self.pulled >= at and self.size == 4 - i then
			self:_pop(3 - i)
			if i == 1 and self.duck and not self.leaves then
				self.leaves = 0
			end
		end
	end
	if self.size == 0 and not self.fall and self.pulled > POPS[3] + 0.25 then
		self:_go("sneeze")
		self:_calm()
	end
end

function Minute:_calm()
	local Stage = self.ctx.Stage
	self.most:Suck(0)
	self.most:Aim(nil)
	self.most:Mood("laugh")
	self.flock:Pull(nil, 0)
	Stage.Fx:Lines(0)
	Stage.Band:Energy(0.1)
	if self.wind then
		self.wind:Stop(0.4)
		self.wind = nil
	end
end

-- He sits in the grass, she sits in his hands. Both look small now.
local HOLD = {
	leftshoulder = V(48, 0, 12),
	rightshoulder = V(48, 0, -12),
	leftelbow = V(46, 0, -16),
	rightelbow = V(46, 0, 16),
	neck = V(-14, 0, 0),
}

function Minute:_sits(dt: number)
	self.rider:Place(self.lap)
	local bob = sin(self.time * 2.2) * 0.04
	local hands = self.lap * CFrame.new(0, 1.7 + bob, -1.9)
	self.handsAt = hands
	-- She sits across them, so that one sees her face and she sees his.
	self.mama:Place(hands * CFrame.Angles(0, rad(150), 0))
	self.mama:Drive(nil)
	self:_lightStep(dt)
end

-- The one light that is left: out of the sneeze, up, around both of them.
function Minute:_lightStep(dt: number)
	if not self.spark then
		return
	end
	self.sparked += dt
	local t = self.sparked
	local around = self.lap.Position + V(0, 3.4, 0)
	local start = (self.handsAt * CFrame.new(0, 1.2, 0)).Position
	local a = t * 2.6 + 1
	local r = 3.1 * smooth(t / 0.8)
	local at = start:Lerp(around, smooth(t / 0.8)) + V(cos(a) * r, sin(t * 2.2) * 0.7, sin(a) * r)
	self.sparkAt = at
	self.spark:At(CFrame.new(at) * CFrame.Angles(0, t * 3, 0), 0.32 + 0.03 * sin(t * 9))
	if self.tail then
		self.tail:Stop()
		self.tail = nil
	end
	self.mama:LookAt(at)
	self.rider:Look(at)
end

function Minute:_sneeze(dt: number)
	self:_at(0, "sit", function()
		self.rider:Pose("sit", HOLD)
		self.rider:Face("sad")
		self.mama:Mood("sad")
		self.mama:LookAt(self.lap.Position + V(0, 5, 0))
	end)
	self:_sits(dt)
	self:_at(0.15, "looks", function()
		self.rider:Look(self.handsAt.Position + V(0, 1, 0))
		self.ctx.Stage.Sound:Voice(LINE, "sad", { body = 0, at = self.handsAt.Position })
	end)
	self:_at(0.75, "sneeze", function()
		self.mama:Mood("calm")
		self.mama:Do("sneeze", { seconds = 0.9 })
	end)
	self:_at(1.3, "light", function()
		self:_play("sneeze", { at = self.handsAt.Position, pitch = 1.3 })
		self:_play("light", { count = 1 })
		self.ctx.Stage.Fx:Burst("stars", self.handsAt.Position + V(0, 1.6, 0), { colour = GOLD, size = 0.8 })
		self.spark = Thing.new(self.ctx.World.Kit, "toon/most_drop", self.parent)
		self.sparked = 0
		self.mama:Mood("happy")
		self.rider:Face("sparkle")
	end)
	if self.time >= SNEEZE then
		self:_go("flight")
	end
end

function Minute:_flies(dt: number)
	local most = self.most
	-- Up, and off to the west over the bridge, faster and faster.
	local t = self.flown
	most:Lift(smooth(t / 1.6) * 34 + max(0, t - 1.4) * 9)
	local far = max(0, t - 1) ^ 2 * 17
	local a, b = self.baron, Config.BRIDGE
	local way = V(b.x - 60 - a.X, 0, b.z - 30 - a.Z).Unit
	local at = a + way * far
	most:Place(CFrame.lookAt(at, at + V(-way.X, 0, -way.Z):Lerp(way, smooth((t - 1.2) / 0.8)) + way * 0.001))
	self.flown += dt
	-- Every drop falls where the path to the bridge will want it.
	self.dropped = self.dropped or 0
	local many = Config.DROPS
	while self.dropped < many and t > 0.5 + self.dropped * 0.16 do
		self.dropped += 1
		local x, z = Rules.drop(self.dropped)
		local ground = V(x, self.height(x, z) + 1.6, z)
		self:_ball(
			most:At("leak").Position,
			function()
				return ground
			end,
			0.7,
			1.6,
			10,
			function()
				self.ctx.Stage.Fx:Burst("land", ground, { size = 0.8, colour = GOLD })
				self:_play("light", { count = self.dropped, at = ground })
				if self.Dropped then
					self.Dropped(self.dropped, ground)
				end
			end
		)
	end
end

function Minute:_away(dt: number)
	self:_at(0, "off", function()
		if self.rider then
			self.rider:Look(nil)
		end
		self:_play("giggle", { at = self.baron, pitch = 0.7 })
	end)
	if not self.told then
		self:_sits(dt)
	end
	if self.time >= AWAY and not self.told then
		self.told = true
		self:_release(0.9)
		self.done()
	end
end

function Minute:_release(seconds: number)
	if self.camera then
		self.camera:Release(seconds)
		self.camera = nil
	end
	if self.light then
		self.light:Release(6)
		self.light = nil
	end
	local hud = self.ctx:Get("Hud")
	if hud and hud.Quiet then
		hud:Quiet("film", false)
	end
end

-- The rider and the kitten of the film go when the real ones are there.
function Minute:Handover()
	local Mount = self.ctx:Get("Mount")
	if Mount then
		Mount:Give("film")
	end
	if self.rider then
		self.rider:Destroy()
		self.rider = nil
		self.mama:Destroy()
		self.mama = nil
		if self.spark then
			self.spark:Destroy()
			self.spark = nil
		end
	end
end

function Minute:Skip()
	if self.told then
		return
	end
	self:_calm()
	self.mill:Set(0)
	self.mill:Pants(1, 0.01)
	self.ctx.Stage.Fx:Flash(Color3.new(1, 1, 1), 0.15, 0.4)
	if self.next then
		for _, body in self.next do
			body:Destroy()
		end
		self.next = nil
	end
	if self.size ~= 0 then
		self.mama:Destroy()
		self.size, self.tall = 0, studs(0)
		self.mama = self:_body(0)
	end
	if self.duck then
		self.duck:Destroy()
		self.duck = nil
	end
	self.fall = nil
	self:_go("flight")
	self.rider:Pose("sit", HOLD)
	self:_sits(0)
	self.told = true
	self:_release(0.2)
	self.done()
end

function Minute:Over(): boolean
	return self.Phase == "over"
end

function Minute:Step(dt: number)
	if self.Phase == "over" then
		return
	end
	self.time += dt
	local phase = self.Phase
	if phase == "wake" then
		self:_wake(dt)
	elseif phase == "ride" then
		self:_rides(dt)
	elseif phase == "thief" then
		self:_thief(dt)
	elseif phase == "pull" then
		self:_pull(dt)
	elseif phase == "sneeze" then
		self:_sneeze(dt)
	elseif phase == "flight" then
		self:_away(dt)
	end
	if self.Phase ~= "sneeze" and self.Phase ~= "flight" then
		self:_seat(dt)
		self.most:Place(CFrame.lookAt(self.baron, V(Config.DENTS[1].x, self.baron.Y, Config.DENTS[1].z)))
	elseif self.Phase == "flight" then
		self:_flies(dt)
		if self.flown > 9 and self.told and not self.rider then
			self:_go("over")
			self.most:Destroy()
			self.most = nil
			return
		end
	else
		self.most:Place(CFrame.lookAt(self.baron, V(Config.SNEEZE.x, self.baron.Y, Config.SNEEZE.z)))
	end
	if self.rider then
		self.rider:Step(dt)
	end
	self:_duckStep(dt)
	self.most:Step(dt)
	self:_rollBalls(dt)
	local fast = if self.Phase == "wake" or self.Phase == "ride" then self.me.speed else 0
	self.flock:Step(dt, self.at and self.at.X or 0, self.at and self.at.Z or 0, fast)
end

-- ─── The picture ─────────────────────────────────────────────────────────────────────

-- Behind her, as Mount films a rider of this size; near = 1 close to him; side = radians round to her right.
function Minute:_behind(dt: number, yaw: number, near: number, side: number): (CFrame, number)
	self.eyeYaw = self.eyeYaw or yaw
	local off = (yaw - self.eyeYaw + math.pi) % (2 * math.pi) - math.pi
	self.eyeYaw += off * (1 - exp(-dt * 2.6))
	local size = self.size + 1
	self.far += (EYE.far[size] - self.far) * (1 - exp(-dt * 5))
	local seen = (self.mama and self.mama.height or self.tall) * EYE.up[size]
	self.eyeTall = (self.eyeTall or seen) + (seen - (self.eyeTall or seen)) * (1 - exp(-dt * 7))
	local top = self.at + V(0, self.eyeTall, 0)
	local him = self.sits + V(0, 2.6, 0)
	local goal = top:Lerp(him, near)
	local far = CLOSE * (self.far / CLOSE) ^ (1 - near)
	local pitch = rad(EYE.pitch + (4 - EYE.pitch) * near)
	local back = CFrame.Angles(0, self.eyeYaw + side, 0) * CFrame.Angles(-pitch, 0, 0)
	local from = goal + back:VectorToWorldSpace(V(0, 0, far))
	local floor = self.height(from.X, from.Z) + 4
	if from.Y < floor then
		from = V(from.X, floor, from.Z)
	end
	return self.ctx.Stage.Camera.look(from, goal), EYE.fov[size] + (46 - EYE.fov[size]) * near
end

function Minute:_side(t: number): number
	return FRONT + (SIDE - FRONT) * smooth((t - SWING) / (SWUNG - SWING))
end

function Minute:_film(dt: number): (CFrame, number)
	local phase, t = self.Phase, self.time
	local look = self.ctx.Stage.Camera.look
	if phase == "wake" then
		return self:_behind(dt, self.me.yaw, 1 - smooth((t - 0.7) / 1.7), self:_side(t))
	elseif phase == "ride" then
		return self:_behind(dt, self.me.yaw, 0, self:_side(WAKE + t))
	elseif phase == "thief" then
		local baron = self.baron
		if t < 0.95 then
			-- Down there, between her paws and the horizon: him.
			local k = smooth(t / 0.95)
			local from = self:_head().Position + V(34, 26, 34)
			return look(from, baron + V(0, 26, 0)), 50 - 22 * k
		elseif t < 4.3 then
			-- Behind his back: the hose goes over the whole land.
			local k = smooth((t - 0.95) / 1)
			local hub = V(Config.MILL.x, self.baron.Y + 92, Config.MILL.z)
			local cloth = self.mill:Cloth()
			local pan = smooth((t - 3.35) / 0.45)
			local from = baron + V(-20, 47, 66)
			local goal = hub:Lerp(V(cloth.X, cloth.Y - 10, cloth.Z), pan)
			return look(from, goal), 44 - 18 * k + 6 * pan
		end
		-- And now you.
		local k = smooth((t - 4.3) / 0.6)
		local from = self.sits + V(0, 5, 0) + (baron - self.sits).Unit * -6
		return look(from, (baron + V(0, 26, 0)):Lerp(self.most:At("mouth").Position, k * 0.7)), 62 - 8 * k
	elseif phase == "pull" then
		local toward = self.baron - self.at
		local yaw = math.atan2(-toward.X, -toward.Z)
		self.eyeYaw = self.eyeYaw or yaw
		return self:_behind(dt, yaw, 0, 0.42)
	elseif phase == "sneeze" then
		-- Close, from the front: two faces.
		local k = smooth(t / SNEEZE)
		local from = (self.lap * CFrame.new(-3.4 + k * 0.7, 3.6, -8.2 + k * 1)).Position
		return look(from, (self.lap * CFrame.new(0, 2.7, -0.9)).Position), 40 - 5 * k
	end
	-- Over his shoulder: the thief gets smaller, the light goes round.
	local k = smooth(t / AWAY)
	local from = (self.lap * CFrame.new(2.6, 4.9 + k * 1.2, 8.5 + k * 2.4)).Position
	local him = self.most and self.most:At("seat").Position or self.baron
	local goal = (self.lap * CFrame.new(0, 3.4, -4)).Position:Lerp(him, 0.55)
	return look(from, goal), 58
end

function Minute:Destroy()
	if self.wind then
		self.wind:Stop(0)
	end
	self:_release(0)
	for _, ball in self.balls do
		ball.thing:Destroy()
	end
	for _, body in self.next or {} do
		body:Destroy()
	end
	if self.duck then
		self.duck:Destroy()
	end
	self:Handover()
	if self.most then
		self.most:Destroy()
	end
	self.flock:Destroy()
end

return Minute
