--[[
	Rides: what the land does with me while it has me: the kick of the toe, seven rounds in the washing machine, the crane, the arms of the bear. It moves the bodies and films;
	the server says when it begins, and puts me down.

	  Rides.kick(ctx, size, from: Vector3, ground) -> ride        ground(x, z) -> height
	  Rides.wash(ctx, wash = { shuts }, ground) -> ride
	  Rides.lift(ctx, size, floor), Rides.hug(ctx, size, floor) -> ride
	  Rides.needle(ctx, size, floor) -> ride                       up and down on the knitting needle, and what one sees from there
	  Rides.sledge(ctx, run) -> ride                               down the quilt (shared/Slope); ride:Tap(at) before a seam
	  Rides.nest(ctx, size, trip, mother) -> ride                  on the feet of the mother (shared/Mother)
	  ride:Step(dt, now) -> boolean                                false = over
	  ride:Flown() -> boolean                                      its way is at the end: the word of the server may end it
	  ride:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Plush
local Config = require(Shared.Config)
local Kick = require(Shared.Kick)
local Mother = require(Shared.Mother)
local Pals = require(Shared.Pals)
local Rules = require(Shared.Slope)
local Slope = require(script.Parent.Slope)
local Wash = require(Shared.Wash)

local Rides = {}
Rides.__index = Rides

local function carry(self: any, body: CFrame, pose: string)
	if self.gone then
		self.carry.body = body -- the picture still wants to know where she would be
		return
	end
	local pet = self.Mount:Body()
	self.carry.body, self.carry.pose = body, pose
	self.carry.hero = pet and pet:Local("back") or body
	self.Mount:Carry(self.carry)
end

local function new(ctx: any, why: string, size: number): any
	local Mount = ctx:Get("Mount")
	local self
	local free = Mount:Take(why, function()
		self.gone = true -- somebody else has taken her (a film, a dream): the ride ends with that, and touches nothing of theirs
	end)
	self = setmetatable({
		gone = not free,
		ctx = ctx,
		Mount = Mount,
		why = why,
		size = size,
		t = 0,
		round = 0,
		carry = { hero = nil, pose = "ride", body = nil, studs = Big.SIZES[size + 1].studs },
	}, Rides)
	return self
end

-- The pictures are about her, wherever the land carries her.
local function rider(self: any): () -> (Vector3, number)
	return function()
		local tall = self.carry.studs
		return self.carry.body.Position + Vector3.new(0, tall * 0.5, 0), tall
	end
end

function Rides.kick(ctx: any, size: number, from: Vector3, ground: (number, number) -> number): any
	local self = new(ctx, "kick", size)
	local kick = Kick.of(size)
	-- Not self.kick: that is Rides.kick for every other ride.
	self.toss, self.from = kick, from
	if kick.hug then
		ctx.Stage.Fx:Burst("hearts", from + Vector3.new(0, self.carry.studs, 0), { size = 4 })
		ctx.Stage.Sound:Play("squeak", { at = from, pitch = 0.5 })
	else
		local x, z = Config.at(kick.x, kick.z)
		self.goal = Vector3.new(x, ground(x, z), z)
		ctx.Stage.Fx:Burst("land", from, { size = 1 + size })
		ctx.Stage.Sound:Play("whoosh", { at = from })
	end
	carry(self, CFrame.new(from), "ride")
	self.film = ctx.Stage.Camera:Take({
		name = "PlushKick",
		priority = 6,
		blend = 0.35,
		subject = rider(self),
		step = function()
			local at = self.carry.body.Position
			local back = if self.goal
				then (self.from - self.goal) * Vector3.new(1, 0, 1)
				else Vector3.xAxis * 60
			local tall = self.carry.studs
			local eye = at + back.Unit * (18 + tall * 2.2) + Vector3.new(0, 7 + tall, 0)
			return ctx.Stage.Camera.look(eye, at + Vector3.new(0, tall * 0.5, 0)), 74, at
		end,
	})
	return self
end

function Rides.wash(ctx: any, wash: any, size: number, ground: (number, number) -> number): any
	local self = new(ctx, "wash", size)
	local x, z = Config.at(Config.WASH.at.x, Config.WASH.at.z)
	local mx, mz = Config.at(Config.WASH.mouth.x, Config.WASH.mouth.z)
	self.drum = wash
	self.middle = Vector3.new(x, ground(x, z) + 70, z)
	self.front = (Vector3.new(mx, 0, mz) - Vector3.new(x, 0, z)).Unit
	self.turned = 0
	carry(self, CFrame.new(self.middle), "ride")
	self.film = ctx.Stage.Camera:Take({
		name = "PlushWash",
		priority = 6,
		blend = 0.6,
		subject = self.middle,
		through = function()
			return true -- the door is glass, and she is behind it
		end,
		step = function()
			-- Through the glass of the door, everything else turns.
			local eye = self.middle + self.front * 128 + Vector3.new(0, 4, 0)
			return ctx.Stage.Camera.look(eye, self.middle), 62, self.middle
		end,
	})
	-- When to hold on: a finger of light in the middle of the glass, until she has found out.
	self.hint = ctx:Get("Hud"):Finger("tap", function()
		local camera = workspace.CurrentCamera
		return if self.holds and camera then camera.ViewportSize / 2 else nil
	end, 0)
	return self
end

-- Along a way of shared/Pals; eye(at) -> where from the camera looks, and at what.
local function along(
	self: any,
	seconds: number,
	way: (number) -> CFrame,
	eye: (Vector3) -> (Vector3, Vector3)
)
	self.way, self.long = way, seconds
	carry(self, way(0), "ride")
	self.film = self.ctx.Stage.Camera:Take({
		name = "PlushPals",
		priority = 6,
		blend = 0.7,
		subject = rider(self),
		step = function()
			local from, to = eye(self.carry.body.Position)
			return self.ctx.Stage.Camera.look(from, to), 66, to
		end,
	})
	return self
end

function Rides.lift(ctx: any, size: number, floor: (number, number) -> number): any
	local self = new(ctx, "lift", size)
	local row = Config.LIFT
	local mx, mz = Config.at(row.x, row.z)
	local base = floor(mx, mz)
	ctx.Stage.Sound:Play("whoosh", { at = Vector3.new(mx, base + 8, mz), pitch = 0.8 })
	return along(self, row.seconds, function(t)
		local x, up, z = Pals.lift(t)
		local nx, _, nz = Pals.lift(math.min(t + 0.01, 1))
		local wx, wz = Config.at(x, z)
		local look = Vector3.new(nx - x, 0, nz - z)
		look = if look.Magnitude > 0.01 then look.Unit else Vector3.zAxis
		-- She hangs out of the bend like on a carousel.
		return CFrame.lookAlong(Vector3.new(wx, base + up, wz), look)
			* CFrame.Angles(0, 0, -0.35 * math.sin(math.min(t, 0.9) / 0.9 * math.pi))
	end, function(at)
		local out = (at - Vector3.new(mx, at.Y, mz)) * Vector3.new(1, 0, 1)
		out = if out.Magnitude > 1 then out.Unit else Vector3.zAxis
		return at + out * (34 + self.carry.studs) + Vector3.new(0, 12, 0), at + Vector3.new(0, 4, 0)
	end)
end

function Rides.hug(ctx: any, size: number, floor: (number, number) -> number): any
	local self = new(ctx, "hug", size)
	local row = Config.HUG
	local mx, mz = Config.at(row.to.x, row.to.z)
	local base = floor(mx, mz)
	local sx, sz = Config.at(row.x, row.z)
	local front = (Vector3.new(sx, 0, sz) - Vector3.new(mx, 0, mz)).Unit
	self.beats = 0
	return along(self, row.seconds, function(t)
		local x, up, z, squeeze = Pals.hug(t)
		local wx, wz = Config.at(x, z)
		return CFrame.lookAlong(Vector3.new(wx, base + up, wz) - front * 14 * squeeze, front)
	end, function(at)
		return at + front * 120 + Vector3.new(0, 36, 0), Vector3.new(mx, base + 80, mz):Lerp(at, 0.55)
	end)
end

function Rides.needle(ctx: any, size: number, floor: (number, number) -> number): any
	local self = new(ctx, "needle", size)
	local row = Config.NEEDLE
	local base = floor(Config.at(row.x, row.z))
	local kx, kz = Config.at(row.knob.x, row.knob.z)
	local lands = Pals.lands()
	-- From the knob to the middle of each land; the first look is where she comes from: out over the pillows.
	local looks = { (Vector3.new(Config.LAND.x, 0, Config.LAND.z) - Vector3.new(kx, 0, kz)).Unit }
	for i, land in lands do
		looks[i + 1] = (Vector3.new(land.x, 0, land.z) - Vector3.new(kx, 0, kz)).Unit
	end
	local function way(): Vector3
		local i, share = Pals.sees(math.min(self.t / row.seconds, 1), #lands)
		local a, b = looks[i], looks[i + 1]
		if a:Dot(b) < -0.98 then
			a = (a + a:Cross(Vector3.yAxis) * 0.3).Unit -- never straight through herself
		end
		return a:Lerp(b, share).Unit
	end
	ctx.Stage.Sound:Play("whoosh", { at = ctx:Get("Mount"):Place().Position, pitch = 1.1 })
	return along(self, row.seconds, function(t)
		local x, up, z = Pals.needle(t)
		local wx, wz = Config.at(x, z)
		return CFrame.lookAlong(Vector3.new(wx, base + up, wz), way())
	end, function(at)
		local look, tall = way(), self.carry.studs
		return at - look * (20 + tall * 1.8) + Vector3.new(0, 8 + tall * 0.9, 0),
			at + look * 60 + Vector3.new(0, tall * 0.5, 0)
	end)
end

function Rides.nest(ctx: any, size: number, trip: any, mother: any): any
	local self = new(ctx, "nest", size)
	local seat = 0
	for i, user in trip.who do
		seat = if user == ctx.Player.UserId then i - 2 else seat
	end
	local long = Mother.long()
	ctx.Stage.Sound:Voice(Config.MOTHER.line, "happy", { body = 2, at = ctx:Get("Mount"):Place().Position })
	along(self, long, function(share)
		-- On her feet, the face where she goes, and with every step it rocks.
		local rocks = math.sin(share * long * 6) * 0.08
		return mother:Body(share * long) * CFrame.new(seat * 4.5, 2.4, -9) * CFrame.Angles(0, 0, rocks)
	end, function(at)
		local body = mother:Body(math.min(self.t, long - 0.01))
		return body.Position + body.LookVector * 52 + body.RightVector * 26 + Vector3.new(0, 22, 0),
			at + Vector3.new(0, 9, 0)
	end)
	self.t = math.max(0, ctx:Now() - trip.began)
	return self
end

function Rides.sledge(ctx: any, run: any): any
	local self = new(ctx, "sledge", run.size)
	local _, all = Rules.long(run)
	-- hops: mine at once, not when the server has said so.
	self.run, self.long, self.seam = table.clone(run), all, 0
	self.run.hops = table.clone(run.hops)
	self.t = math.max(0, ctx:Now() - run.began)
	local body, seat = Slope.body(self.run, self.t)
	carry(self, body * CFrame.new(0, seat, 0), "ride")
	self.film = ctx.Stage.Camera:Take({
		name = "PlushSledge",
		priority = 6,
		blend = 0.6,
		subject = rider(self),
		step = function()
			local tall = self.carry.studs
			local _, _, hop, turn = Rules.at(self.run, self.t)
			local look = Vector3.new(-math.cos(turn * math.pi), 0, -math.sin(turn * math.pi))
			local at = self.carry.body.Position - Vector3.new(0, hop * 0.45, 0)
			local eye = at - look * (17 + tall * 2) + Vector3.new(0, 8 + tall * 1.1, 0)
			-- Up she looks at her who holds the quilt, down at the whole land.
			local to = at + look * 60 + Vector3.new(0, if turn < 0.5 then 26 else -4, 0)
			return ctx.Stage.Camera.look(eye, to), 72 + 8 * turn, at
		end,
	})
	self.hint = ctx:Get("Hud"):Finger("tap", function()
		local camera = workspace.CurrentCamera
		return if self.holds and camera then camera.ViewportSize * Vector2.new(0.5, 0.7) else nil
	end, 0)
	ctx.Stage.Sound:Play("whoosh", { at = body.Position, pitch = 0.9 })
	return self
end

-- A finger: does this seam throw me high? Known here at once, the server counts it.
function Rides:Tap(at: number): boolean
	local n = self.run and Rules.tap(self.run, at - self.run.began)
	if not n or self.run.hops["k" .. n] then
		return false
	end
	self.run.hops["k" .. n] = true
	return true
end

function Rides:_sledge(now: number): boolean
	local ctx, run = self.ctx, self.run
	self.t = math.max(now - run.began, 0)
	local body, seat = Slope.body(run, math.min(self.t, self.long))
	carry(self, body * CFrame.new(0, seat, 0), "ride")
	local pulled = Rules.long(run)
	local down = self.t - pulled - Config.SLOPE.sits
	local nearest = Rules.tap(run, self.t)
	self.holds = nearest ~= nil and not run.hops["k" .. nearest]
	local at = self.carry.body.Position
	for n = self.seam + 1, #Config.SLOPE.seams do
		if down < Rules.crest(run.size, n) then
			break
		end
		self.seam = n
		local high = run.hops["k" .. n]
		ctx.Stage.Sound:Play(if high then "bounce" else "rustle", { at = at, pitch = 1.4 - run.size * 0.2 })
		ctx.Stage.Buzz(if high then "medium" else "light")
		if high then
			ctx.Stage.Fx:Burst("feathers", at, { size = 1 + run.size * 0.7 })
		end
	end
	if self.t >= self.long and not self.down then
		self.down = true
		ctx.Stage.Fx:Burst("poof", at, { size = 1.5 + run.size })
		ctx.Stage.Sound:Play("land", { at = at })
	end
	return self.t < self.long + 1
end

function Rides:Step(dt: number, now: number): boolean
	self.t += dt
	if self.gone then
		return false
	end
	if self.run then
		return self:_sledge(now)
	end
	if self.toss then
		if self.toss.hug then
			local squeeze = math.sin(math.min(self.t / self.toss.seconds, 1) * math.pi)
			carry(
				self,
				CFrame.new(self.from) * CFrame.Angles(0, 0, math.sin(self.t * 5) * 0.05 * squeeze),
				"ride"
			)
			return self.t < self.toss.seconds
		end
		local share = math.min(self.t / self.toss.seconds, 1)
		local from, goal = self.from, self.goal
		local x, y, z, turn =
			Kick.at(self.size, from.X - Config.LAND.x, from.Y, from.Z - Config.LAND.z, goal.Y, share)
		local wx, wz = Config.at(x, z)
		local way = CFrame.lookAt(Vector3.new(from.X, 0, from.Z), Vector3.new(goal.X, 0, goal.Z)).Rotation
		-- Round her own middle, not her feet; without motion she flies upright.
		local half = CFrame.new(0, self.carry.studs / 2, 0)
		local Prefs = self.ctx.Prefs
		local spin = if Prefs and not Prefs.Motion() then 0 else -turn
		carry(self, CFrame.new(wx, y, wz) * way * half * CFrame.Angles(spin, 0, 0) * half:Inverse(), "ride")
		if share >= 1 and not self.down then
			self.down = true
			self.ctx.Stage.Fx:Burst("poof", goal, { size = 1 + self.size })
			self.ctx.Stage.Sound:Play("bounce", { at = goal, pitch = 1.3 - self.size * 0.2 })
		end
		-- Down there she waits for the word of the server, not longer than a second.
		return self.t < self.toss.seconds + 1
	end
	if self.way then
		carry(self, self.way(math.min(self.t / self.long, 1)), "ride")
		-- His heart beats in the rhythm of hers.
		if self.beats and self.t < self.long * Config.HUG.lifts and self.t > 0.8 * (self.beats + 1) then
			self.beats += 1
			local at = self.carry.body.Position
			self.ctx.Stage.Sound:Play("heart", { at = at, pitch = 0.7 })
			self.ctx.Stage.Fx:Burst(
				"hearts",
				at + Vector3.new(0, self.carry.studs, 0),
				{ size = 1 + self.beats * 0.3 }
			)
			self.ctx.Stage.Buzz("light")
		end
		return self.t < self.long + 1
	end
	local phase, round, share = Wash.phase(self.drum, now)
	if phase == "over" and now > self.drum.shuts + #Config.WASH.rounds * Config.WASH.round + 2 then
		return false
	end
	local holds = phase == "turns" and share >= Config.WASH.early
	if holds and not self.holds then
		self.ctx.Stage.Sound:Play("creak", { at = self.middle, pitch = 0.8 + round * 0.06 })
	end
	self.holds = holds
	local tall, turn = self.carry.studs, 0
	if phase == "turns" then
		if round ~= self.round then
			self.round = round
			self.ctx.Stage.Sound:Play("splash", { at = self.middle, pitch = 0.8 + round * 0.06 })
			self.ctx.Stage.Fx:Burst("bubbles", self.middle, { size = 5 })
		end
		turn = Wash.spin(round, share)
	end
	-- A large one fills the drum and only sways; the smaller, the higher the wall takes her.
	local reach = math.max(54 - tall * 0.55, 0)
	local lift = if phase == "turns" then math.sin(turn) * (1.5 - self.size * 0.35) else 0
	local side = self.front:Cross(Vector3.yAxis)
	local at = self.middle + side * math.sin(lift) * reach - Vector3.new(0, math.cos(lift) * reach, 0)
	if self.size == 3 then
		at = self.middle - Vector3.new(0, tall * 0.62, 0)
	end
	carry(self, CFrame.lookAlong(at, self.front) * CFrame.Angles(0, 0, lift * 0.8), "ride")
	return true
end

function Rides:Flown(): boolean
	local long = self.toss and self.toss.seconds or self.long
	return long == nil or self.t >= long
end

function Rides:Destroy()
	if self.hint then
		self.hint()
	end
	self.film:Release(0.6)
	if not self.gone then
		self.Mount:Carry(nil)
		self.Mount:Give(self.why)
	end
end

return Rides
