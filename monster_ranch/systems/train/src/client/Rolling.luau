--[[
	Rolling: the train as one sees it from outside. One world clock, one row (shared/Visit): everybody sees the same.
	Two of his people throw the rails down before him, behind him they hop up again and into the back door. He comes out of a tunnel that is
	painted on boards. What he draws in is lifted off its ground, turns, and is a crumb when it is in the funnel.

		Rolling.Names(see) -> { recipe }     Rolling.new(ctx, see)     rolling:Step(dt, see, now)     rolling:Destroy()
		rolling:Mouth() -> Vector3           the funnel
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Train
local Config = require(Shared.Config)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Run = require(Shared.Run)
local Way = require(Shared.Way)
local Plan = require(Shared.Plan)
local Pop = require(script.Parent.Pop)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local BACK = TURN(0, math.pi, 0) -- recipes look along +z, the way goes to -z
local UP = 1.6 -- the top of the rails over the ground of the way
local GAP = 8 -- a piece of rail
local WHEEL = 3.5
local AXLES = { { -10.5, -2.5, 5.5 }, { -8, 8 }, { -8, 8 }, { -8, 8 } }
local WIDTH = { 1, 3, 8, 20 } -- half of a body beside him
local SMOKE = Color3.fromRGB(52, 36, 70)
local FOLK = { toon = "nib", plush = "tuck", jelly = "drip" }

local Rolling = {}
Rolling.__index = Rolling

local function house(ctx: any, key: string): any
	return ctx:Get("Land"):Thing(key)
end

function Rolling.Names(_see: any): { string }
	return {
		"train/engine",
		"train/funnel",
		"train/axle",
		"train/rod",
		"train/car_1",
		"train/car_2",
		"train/car_3",
		"train/rail",
		"train/leg",
		"train/tunnel",
		"train/patch",
		"train/handcar",
		"toon/folk_baron",
		"toon/folk_baron_head",
		"toon/folk_baron_arm",
		"toon/folk_baron_foot",
		"toon/baron_hat",
		"toon/baron_nose",
	}
end

function Rolling.new(ctx: any, see: any): any
	local self = setmetatable({
		ctx = ctx,
		of = see.at,
		land = see.land,
		way = Way.of(see.land),
		rails = {},
		flying = {},
		hidden = {},
		push = {},
		time = 0,
		gulp = 0,
		gulps = 0,
		err = 0,
		size = 1,
		grown = 0,
	}, Rolling) :: any
	self.folder = Instance.new("Folder")
	self.folder.Name = "Train"
	self.folder.Parent = workspace
	local Folk = ctx:Get("Folk")
	local function thing(name: string)
		return Folk:Thing(name, self.folder, { shadow = true })
	end
	self.engine, self.funnel, self.rod = thing("train/engine"), thing("train/funnel"), thing("train/rod")
	self.cars, self.axles = {}, {}
	for n = 1, 3 do
		self.cars[n] = thing("train/car_" .. n)
	end
	for n, list in AXLES do
		self.axles[n] = {}
		for i in list do
			self.axles[n][i] = thing("train/axle")
		end
	end
	self.baron = Folk:Body(self.folder, "baron")
	self.nibs = { Folk:Body(self.folder, FOLK[see.land]), Folk:Body(self.folder, FOLK[see.land]) }
	self.tunnel = ctx.World.Kit:Put("train/tunnel", CF(0, -500, 0), { parent = self.folder, shadow = true })
	self.smoke = Instance.new("Part")
	self.smoke.Name, self.smoke.Anchored, self.smoke.CanCollide, self.smoke.CanQuery =
		"Chimney", true, false, false
	self.smoke.Transparency, self.smoke.Size, self.smoke.Parent = 1, Vector3.one, self.folder
	self.loop =
		ctx.Stage.Fx:Loop("smoke", self.smoke, { size = 3.2, colour = SMOKE, life = 1.5, count = 1.3 })
	local at = self.way:At(self.way.door)
	self.tunnel:PivotTo(CF(at.X, ctx:Get("Land"):Height(at.X, at.Z), at.Z) * at.Rotation * CF(0, 0, 1.2))
	return self
end

-- ─── Where ───────────────────────────────────────────────────────────────────────────

function Rolling:_pose(part: number, half: number): CFrame
	local s = self.s - part
	local a, b = self.way:At(s + half).Position, self.way:At(s - half).Position
	return CFrame.lookAt((a + b) / 2, a) * CF(0, UP, 0)
end

-- A part of him is there once it has come out of the painted hole, and until he goes home through it.
function Rolling:_out(see: any, part: number): boolean
	local gone = self.s - part - self.way.door
	if gone < 0 then
		return false
	elseif see.phase == "away" then
		local then_ = Run.at(see.run, see.since) - self.way.door
		return gone < (math.floor(then_ / self.way.long) + 1) * self.way.long
	end
	return true
end

function Rolling:Mouth(): Vector3
	return self.mouth or V(0, 0, 0)
end

-- ─── Rails ───────────────────────────────────────────────────────────────────────────

function Rolling:_rails(see: any, nose: number, tail: number)
	local Kit, Land = self.ctx.World.Kit, self.ctx:Get("Land")
	local first, last = math.ceil((tail - Config.RAILS[2]) / GAP), math.floor((nose + Config.RAILS[1]) / GAP)
	local most = math.huge
	if see.phase == "away" then
		most = self.way.door
			+ (math.floor((Run.at(see.run, see.since) - self.way.door) / self.way.long) + 1)
				* self.way.long
	end
	for n, rail in self.rails do
		if n < first or n > last or n * GAP > most then
			Kit:Drop(rail.it)
			if rail.leg then
				rail.leg:Destroy()
			end
			self.rails[n] = nil
		end
	end
	for n = first, last do
		local s = n * GAP
		if s < self.way.door or s > most then
			continue
		end
		local rail = self.rails[n]
		if not rail then
			local at = self.way:At(s)
			rail = {
				at = at * CF(0, UP, 0),
				it = Kit:Put("train/rail", at, { parent = self.folder, shadow = false }),
			}
			local gap = at.Y + UP - 1.4 - Land:Height(at.X, at.Z)
			if gap > 2.4 then
				rail.leg = self.ctx:Get("Folk"):Thing("train/leg", self.folder)
				rail.gap = gap
			end
			self.rails[n] = rail
		end
		local ahead, behind = s - nose, tail - s
		local far = Config.RAILS[1]
		local thrown = math.clamp((far - ahead) / 34, 0, 1)
		local eaten = math.clamp((behind - 30) / 30, 0, 1)
		if ahead > 0 and thrown < 1 then
			-- From the bumper in an arc beside him, never before his face; it turns over once and lies.
			local from = self:_pose(-15, 2) * CF(if n % 2 == 0 then 4 else -4, 5, 0)
			local u = Ease.inOutQuad(thrown)
			local out = math.sin(thrown * math.pi)
			local p = from.Position:Lerp(rail.at.Position, u)
				+ V(0, 13 * out, 0)
				+ from.RightVector * ((if n % 2 == 0 then 15 else -15) * out)
			rail.it:PivotTo(
				CF(p) * rail.at.Rotation * TURN((1 - thrown) * 2 * math.pi, 0, (1 - thrown) * 0.8)
			)
			rail.lies = false
		elseif eaten > 0 then
			local to = self:_pose(Config.TAIL - 2, 2) * CF(0, 7, 0)
			local p = rail.at.Position:Lerp(to.Position, eaten ^ 1.6) + V(0, 12 * 4 * eaten * (1 - eaten), 0)
			rail.it:PivotTo(CF(p) * rail.at.Rotation * TURN(-eaten * 5, 0, 0))
			rail.lies = false
		elseif not rail.lies then
			rail.lies = true
			rail.it:PivotTo(rail.at)
			if rail.leg then
				rail.leg:At(rail.at * CF(0, -1.4, 0), 1, V(1, rail.gap / 10, 1))
			end
			if ahead > 0 then
				self.ctx.Stage.Sound:Play(
					"clank",
					{ at = rail.at.Position, pitch = 1.1 + n % 3 * 0.12, volume = 0.5 }
				)
			end
		end
		if rail.leg then
			rail.leg:Show(rail.lies == true)
		end
	end
end

-- ─── Houses ──────────────────────────────────────────────────────────────────────────

function Rolling:Hide(key: string, on: boolean)
	local row = house(self.ctx, key)
	if not row then
		return
	end
	if on then
		self.hidden[key] = true
		self.ctx:Get("Land"):Lay(row, CF(0, -300, 0))
	elseif self.hidden[key] then
		self.hidden[key] = nil
		self.ctx:Get("Land"):Lay(row, nil)
	end
end

-- Lifted, turned, a crumb.
function Rolling:_drawn(key: string, t: number, dt: number)
	local row, one = house(self.ctx, key), self.flying[key]
	if not row then
		return
	end
	local Land = self.ctx:Get("Land")
	local base = CF(row.x, Land:Floor(row.x, row.z), row.z) * TURN(0, row.turn or 0, 0)
	if t < 0 then
		-- It feels something: it trembles, stretches towards him, and holds on to its garden.
		local k = (t + 1.1) / 1.1
		Land:Lay(
			row,
			base * TURN(0, 0, math.sin(self.time * 34) * 0.05 * k) * CF(0, 1.4 * k * k, 0) * base:Inverse()
		)
		return
	end
	if not one then
		self:Hide(key, true)
		one = {
			it = self.ctx:Get("Folk"):Thing(row.recipe, self.folder, { shadow = true }),
			scale = row.scale or 1,
		}
		self.flying[key] = one
		one.trail = self.ctx.Stage.Fx:Trail(
			one.it.it,
			{ width = 5, life = 0.5, colour = Color3.fromRGB(255, 240, 200) }
		)
		self.ctx.Stage.Sound:Play("pop", { at = base.Position, pitch = 0.7 })
		self.ctx.Stage.Sound:Play("whoosh", { at = base.Position, pitch = 0.8 })
		self.ctx.Stage.Fx:Burst("dust", base.Position + V(0, 2, 0), { size = 4, ground = base.Y })
		self.ctx.Stage.Fx:Burst("crumbs", base.Position + V(0, 6, 0), { size = 3 })
	end
	local u = math.clamp(t / Config.SUCK, 0, 1)
	local to = self:Mouth()
	local away = u ^ 1.7
	local p = base.Position:Lerp(to, away) + V(0, 34 * 4 * u * (1 - u) * 0.8, 0)
	-- Round the funnel once before it goes in.
	local ring = math.max(0, u - 0.62) / 0.38
	p += V(math.sin(ring * 7), 0, math.cos(ring * 7)) * 11 * math.sin(ring * math.pi)
	local scale = one.scale * math.max(0.06, 1 - 0.3 * u - 0.7 * u ^ 5) -- large until it is over him: then, plop, a crumb
	one.it:At(
		CF(p) * TURN(u * 5, u * 9, u * 3),
		scale,
		V(1 - 0.2 * math.sin(u * math.pi), 1 + 0.35 * math.sin(u * math.pi), 1)
	)
	if u >= 1 then
		one.trail:Stop()
		one.it:Destroy()
		self.flying[key] = nil
		self.gulp, self.gulps = 1, self.gulps + 1
		self.ctx.Stage.Sound:Play("gulp", { at = to, pitch = 0.75, volume = 1.3 })
		self.ctx.Stage.Fx:Burst("stars", to, { size = 3 })
		self.baron:Mood("cheer")
		self.baron:Hop(1.6)
		self.cheers = self.time + 1.6
	end
	return dt
end

function Rolling:_houses(see: any, now: number, dt: number)
	for key, there in see.taken do
		local got = see.got[key]
		if see.phase == "popped" then
			if got and not (see.home and see.home[key]) then
				if not self.hidden[key] then
					self:Hide(key, true)
				end
			else
				self:Hide(key, false)
			end
		elseif see.phase == "away" then
			self:Hide(key, false)
		else
			-- The clock of the way says when, not the server's word: everybody sees it in the same moment.
			local _, v = Run.at(see.run, now)
			local t = if got
				then now - got
				elseif self.s >= there then 0
				else (self.s - there) / math.max(v, 2)
			if t > Config.SUCK + 0.6 then
				if not self.hidden[key] then
					self:Hide(key, true)
				end
				if self.flying[key] then
					self:_drawn(key, t, dt)
				end
			elseif t > -1.1 then
				self:_drawn(key, t, dt)
			end
		end
	end
end

-- ─── Who holds him ───────────────────────────────────────────────────────────────────

-- The folk of the village, one more every five seconds: they push with their whole back, and it does not look as if it helped.
function Rolling:_pushers(see: any, dt: number)
	local want = if see.phase == "rides" then see.folk or 0 else 0
	local Land, Folk = self.ctx:Get("Land"), self.ctx:Get("Folk")
	for n = 1, 5 do
		local one = self.push[n]
		if n <= want and not one then
			one = { body = Folk:Body(self.folder, FOLK[self.land]), in_ = 0 }
			self.push[n] = one
			self.ctx.Stage.Sound:Play("squeak", { at = self:Mouth(), pitch = 1.2 + n * 0.1 })
		elseif one and n > want then
			one.in_ -= dt * 1.4
			if one.in_ <= 0 then
				one.body:Destroy()
				self.push[n] = nil
				continue
			end
		end
		if one then
			if n <= want then
				one.in_ = math.min(1, one.in_ + dt * 0.8)
			end
			local side = ({ 0.4, -1.2, 1.9, -2.6, 3.3 })[n]
			local spot = self:_pose(-Config.NOSE - 3.4, 2) * CF(side * 3, 0, 0)
			local from = spot * CF((if side > 0 then 1 else -1) * 46 * (1 - one.in_), 0, -10 * (1 - one.in_))
			local p = V(from.X, Land:Height(from.X, from.Z), from.Z)
			local there = one.in_ >= 1
			local face = if there then spot.Position + spot.LookVector * -9 else spot.Position
			one.body:Place(CFrame.lookAt(p, V(face.X, p.Y, face.Z)) * TURN(if there then -0.28 else 0, 0, 0))
			one.body:Mood(if there then "hug" else "calm")
			one.body:Go(if there then 9 else 46)
			one.body:Step(dt)
		end
	end
end

-- Whoever is in his way is bumped, and never hurt: small ones fly aside in a bow, large ones hop along before him.
function Rolling:_bump(v: number)
	local Mount = self.ctx:Get("Mount")
	local at = Mount:Place()
	if not at or Mount:Busy() or self.time < (self.bumped or 0) then
		return
	end
	local rel = self:_pose(0, 8):PointToObjectSpace(at.Position)
	if rel.Magnitude > 170 or rel.Y > 16 or rel.Y < -30 then
		return
	end
	local size = Mount:Size()
	local s, aside = self.way:Near(at.X, at.Z)
	local wide = Config.WIDE + WIDTH[size + 1]
	local ahead = (s - (self.s % self.way.long) + self.way.long / 2) % self.way.long - self.way.long / 2
	if math.abs(aside) > wide or ahead < -Config.TAIL + 6 or ahead > Config.NOSE + WIDTH[size + 1] then
		return
	end
	local look, right = self.way:At(s).LookVector, self.way:At(s).RightVector
	local side = if aside >= 0 then 1 else -1
	local Stage = self.ctx.Stage
	if ahead > Config.NOSE - 8 and size >= 2 then
		if v > 0.8 then
			self.bumped = self.time + 0.3
			Mount:Fling(9, look.X * (v + 6), look.Z * (v + 6))
			Stage.Fx:Burst("step", at.Position, { size = 3 + size * 2, ground = at.Y })
			Stage.Sound:Play("thud", { at = at.Position, pitch = 1.2 - 0.2 * size })
		end
	elseif v > 6 then
		self.bumped = self.time + 0.7
		Mount:Fling(46, right.X * side * 40 + look.X * v, right.Z * side * 40 + look.Z * v)
		Stage.Sound:Play("bounce", { at = at.Position, pitch = 1.3 })
		Stage.Fx:Burst("stars", at.Position + V(0, 3, 0), { size = 1.6 })
	else
		self.bumped = self.time + 0.12
		Mount:Fling(7, right.X * side * 14, right.Z * side * 14)
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Rolling:Step(dt: number, see: any, now: number)
	if not see then
		return
	end
	self.time += dt
	if self.time > (self.asked or 0) and see.phase == "rides" then
		self.asked = self.time + 8
		self.ctx.World.Kit:Expect(
			require(script.Parent.Inside).Names(see, see.kinds or Plan.kinds(see.seed)),
			12
		)
	end
	local s, v = Run.at(see.run, now)
	-- The word of the server comes a little late: he slides there instead of jumping.
	if self.run ~= see.run.at and self.s then
		self.err = math.clamp(self.s - s, -8, 8)
	end
	self.run = see.run.at
	self.err *= math.exp(-dt * 4)
	s += self.err
	local was = self.s or s
	self.s = s
	if see.phase == "popped" then
		self.pop = self.pop or Pop.new(self, see)
		self.pop:Step(dt, see, now)
	end
	local waits = now < see.at
	local labour = if see.phase == "rides" and see.lights > 0 then math.min(1, see.lights / 4) else 0
	-- Wheels that turn on the spot when somebody holds him.
	self.spin = (self.spin or 0)
		+ (s - was) / WHEEL
		+ labour * dt * 14 * (0.6 + 0.4 * math.sin(self.time * 3))
	self.gulp = math.max(0, self.gulp - dt * 1.7)
	local beat = s / 7 + labour * self.time * 3
	local puff = math.abs(math.sin(beat * math.pi)) ^ 3
	local shake = labour * math.sin(self.time * 47) * 0.12
	local size = self.size
	local swell = self.swell or 0
	local engine = self:_pose(0, 8)
		* CF(shake, 0.25 * puff * size, 0)
		* TURN(labour * 0.05 * math.sin(self.time * 5.3) + 0.004, 0, 0.02 * math.sin(s / 9))
	self.at = engine
	local out = self:_out(see, 0) and not waits
	local form = V(
		1 + 0.05 * puff + swell * 0.55,
		1 - 0.04 * puff + swell * 0.4,
		1 + swell * 0.12 + 0.03 * labour * math.sin(self.time * 9)
	)
	self.engine:Show(out)
	self.engine:At(engine * BACK, size, form)
	local g = self.gulp
	local neck = engine * CF(0, 16.4 * form.Y * size, -6.5 * form.Z * size)
	self.funnel:Show(out)
	self.funnel:At(
		neck * BACK * TURN(0.12 * math.sin(self.time * 2.1), 0, 0.1 * math.sin(self.time * 1.7)),
		size,
		V(
			1 + 0.3 * math.sin(g * 12) * g + swell * 0.5,
			1 - 0.35 * math.sin(g * 12) * g + swell * 0.3,
			1 + 0.3 * math.sin(g * 12) * g + swell * 0.5
		)
	)
	self.mouth = (neck * CF(0, 11 * size, -1.6 * size)).Position
	self.rod:Show(out)
	self.rod:At(
		engine
			* BACK
			* CF(0, (3.5 + 1.3 * math.sin(self.spin)) * size, (-2.5 + 1.3 * math.cos(self.spin)) * size),
		size
	)
	for n, list in self.axles do
		local cf = if n == 1 then engine else self:_car(n - 1, size)
		local there = not waits and self:_out(see, Config.CARS[n])
		if n > 1 then
			self.cars[n - 1]:Show(there)
			local wave = math.sin(beat * math.pi - n * 0.9)
			self.cars[n - 1]:At(
				cf * BACK,
				size,
				V(1 + 0.02 * wave + swell * 0.4, 1 - 0.03 * wave + swell * 0.3, 1)
			)
		end
		for i, axle in list do
			axle:Show(there)
			axle:At(cf * BACK * CF(0, WHEEL * size, AXLES[n][i] * size) * TURN(self.spin, 0, 0), size)
		end
	end
	self:_crew(see, engine, size, dt, waits, out)
	self.smoke.CFrame = engine * CF(0.6 * size, 26 * size, 1 * size)
	self.loop:Set(if out and not self.pop then 0.35 + 0.65 * math.max(labour, v / Config.FAST) else 0)
	if see.phase ~= "popped" then
		self:_rails(see, s + Config.NOSE, s - Config.TAIL)
		if not waits then
			self:_houses(see, now, dt)
			self:_bump(v)
		end
	end
	self:_pushers(see, dt)
	-- What one hears: chuff, and when he is held, creaking and a machine that complains.
	if out and see.phase ~= "popped" and math.floor(beat) ~= self.beaten then
		self.beaten = math.floor(beat)
		local Sound = self.ctx.Stage.Sound
		Sound:Play("chuff", { at = engine.Position, pitch = 0.85 + 0.25 * v / Config.FAST, volume = 0.9 })
		if labour > 0 and self.beaten % 2 == 0 then
			Sound:Play("creak", { at = engine.Position, pitch = 0.9 })
			self.ctx.Stage.Fx:Burst("sparks", (engine * CF(5, 1, 4)).Position, { size = 1.6 })
			self.ctx.Stage.Fx:Burst("dust", (engine * CF(-5, 1, 8)).Position, { size = 2.2 })
		end
	end
end

function Rolling:_car(n: number, size: number): CFrame
	-- When he shrinks they come after him, buffer to buffer.
	return self:_pose(Config.CARS[n + 1] * size, 8 * size)
		* CF(0, 0.2 * math.sin(self.s / 5 + n), 0)
		* TURN(0, 0, 0.025 * math.sin(self.s / 11 + n * 2))
end

function Rolling:_crew(see: any, engine: CFrame, size: number, dt: number, waits: boolean, out: boolean)
	local baron = self.baron
	if self.pop then
		self.pop:Crew(dt)
		return
	end
	baron:Show(out)
	if out then
		baron:Place(engine * CF(0, 21.4 * size, 9.6 * size))
		if (self.cheers or 0) < self.time then
			baron:Mood(
				if see.lights > 0 and see.lights < 8 then "duck" elseif see.lights >= 8 then "sulk" else "brim"
			)
		end
		-- With every house his hat is a number too large for him again.
		self.grown += ((1.15 + 0.09 * self.gulps) - self.grown) * math.min(1, dt * 6)
		baron:Grow("hat", self.grown)
		baron:Step(dt)
	end
	for n, nib in self.nibs do
		local side = if n == 1 then 1 else -1
		if waits then
			-- They set the tunnel down, one on each side, and step back to see whether it hangs straight.
			local at = self.way:At(self.way.door) * CF(side * 24, 0, -9)
			local y = self.ctx:Get("Land"):Height(at.X, at.Z)
			nib:Show(true)
			nib:Place(CF(at.X, y, at.Z) * at.Rotation * TURN(0, math.pi + side * 0.4, 0))
			nib:Mood(if (self.time + n) % 5 < 2.5 then "point" else "hug")
			nib:Step(dt)
		else
			nib:Show(out)
			if out then
				nib:Place(engine * CF(side * 4.2, 4.2, -14))
				nib:Mood(if n == 1 then "juggle" else "elggug")
				nib:Step(dt)
			end
		end
	end
end

function Rolling:Destroy()
	for key in self.hidden do
		self:Hide(key, false)
	end
	for _, one in self.flying do
		one.trail:Stop()
		one.it:Destroy()
	end
	local Kit = self.ctx.World.Kit
	for _, rail in self.rails do
		Kit:Drop(rail.it)
		if rail.leg then
			rail.leg:Destroy()
		end
	end
	for _, one in self.push do
		one.body:Destroy()
	end
	if self.pop then
		self.pop:Destroy()
	end
	self.engine:Destroy()
	self.funnel:Destroy()
	self.rod:Destroy()
	for n, list in self.axles do
		if self.cars[n] then
			self.cars[n]:Destroy()
		end
		for _, axle in list do
			axle:Destroy()
		end
	end
	self.baron:Destroy()
	for _, nib in self.nibs do
		nib:Destroy()
	end
	Kit:Drop(self.tunnel)
	self.loop:Stop()
	self.folder:Destroy()
end

return Rolling
