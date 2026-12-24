--[[
	Granny: what lives in Granny Bun's Hollow (shared/Covers, Kit/covers). She is always cold. Only a picture on each screen.

		Granny.new(cave) -> den        cave = client/Cave: frame, _put, lit
		den:Step(now, at)              at = where I am, in the frame of the cave
		den:Destroy()

	- One corner of the uppermost blanket has a tassel and twitches. Whoever comes to it has it in her paws, and running pulls it off: up it goes and
	  hangs itself on the wall. The heap gets lower, whoever is under it breathes, and every third time turns over.
	- Under the ninth sit three. They thought nobody was looking for them any more. The oven is so glad that a bun jumps out and stays with her,
	  also outside (server: global.Hills.drawn).
	- Then Granny Bun has no blanket, and has to sneeze, and all nine lie where they lay before.
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Covers = require(Hills.Covers)
local Fellow = require(script.Parent.Fellow)
local Inside = require(script.Parent.Inside)

local Granny = {}
Granny.__index = Granny

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -400, 0)
local sin, clamp, abs = math.sin, math.clamp, math.abs
local MANY, OVEN = Covers.MANY, Covers.OVEN
local FLY, COLD, BACK = 1.5, 16, 0.16 -- seconds up to its hook; without blankets; between two that come back
local GRAB = 4.6
local OVEN_AT = C(OVEN.x, 0, OVEN.z)
local OVEN_SIZE = 1.25

function Granny.new(cave: any): any
	local ctx, frame = cave.ctx, cave.frame
	local self = setmetatable({
		ctx = ctx,
		cave = cave,
		frame = frame,
		own = {},
		covers = {},
		flats = {},
		lost = {},
		jolt = -9,
		glad = -99,
	}, Granny)
	Covers.left = MANY
	local function put(name: string, at: CFrame, options: any?): any
		return cave:_put("covers/" .. name, at, options)
	end
	for _, name in { "walls", "roof", "floor" } do
		put(name, C())
	end
	self.moon = put("moon", C(0, 34, 4), { scale = 1.3 })
	self.oven = put("oven", OVEN_AT, { scale = OVEN_SIZE })
	self.eyes = put("eyes", OVEN_AT, { scale = OVEN_SIZE })
	self.smile = put("eyes_glad", AWAY, { scale = OVEN_SIZE })
	self.corner = put("corner", AWAY)
	self.bun = put("bun", AWAY)
	for n = 1, MANY do
		self.covers[n] = put("cover" .. n, AWAY)
		self.flats[n] = { thing = put("flat" .. n, AWAY), doing = "lies", since = -9 }
	end
	self.covers[MANY]:PivotTo(frame)
	for i, row in Covers.LOST do
		self.lost[i] = {
			thing = cave:_put(row[1], AWAY, { scale = row[5] }),
			at = C(row[2], 0, row[3]) * A(0, math.rad(row[4]), 0),
		}
	end
	for _, row in Covers.Crumbs do
		cave:_put(row[1], C(row[2], 0, row[3]) * A(0, math.rad(row[4]), 0), { scale = row[5] })
	end
	local holder = Inside.holder(frame)
	table.insert(self.own, holder)
	self.light = Inside.beam(holder, frame * Vector3.new(0, 24, 6), 66, 150, Color3.fromRGB(255, 222, 160))
	self.fire = Inside.lamp(holder, frame * Vector3.new(0, 7, OVEN.z + 17), 38, Color3.fromRGB(255, 140, 70))
	self.glow = Inside.lamp(holder, frame * Vector3.new(0, 20, 4), 74, Color3.fromRGB(255, 205, 150))
	return self
end

function Granny:_at(p: Vector3): Vector3
	return (self.frame * C(p)).Position
end

local function middle(): Vector3
	return Vector3.new(0, Covers.mound(0, 0, Covers.left) + 4, 0)
end

-- It slips off the heap.
function Granny:_off(now: number)
	local Stage, n = self.ctx.Stage, Covers.left
	local at = self:_at(middle())
	self.covers[n]:PivotTo(self.frame * AWAY)
	Covers.left = n - 1
	if n > 1 then
		self.covers[n - 1]:PivotTo(self.frame)
	end
	local flat = self.flats[n]
	flat.doing, flat.since, flat.from = "up", now, middle() + Vector3.new(0, 8, 0)
	self.held, self.jolt = nil, now
	Stage.Sound:Play("whoosh", { at = at, pitch = 0.8 + (MANY - n) * 0.05 })
	Stage.Fx:Burst("feathers", at, { size = 4, ground = self.frame.Y })
	if n == 1 then
		self.found = now
		self.glad, self.cave.lit = now, now
		Stage.Sound:Play("cheer", { at = at })
		Stage.Fx:Burst("hearts", at, { size = 4 })
	elseif n % 3 == 1 then -- "five more minutes"
		Stage.Sound:Voice(self.cave.row.line, "snore", { kg = 20, at = at })
	end
end

function Granny:_corner(now: number, at: Vector3)
	local n = Covers.left
	if n == 0 or self.sneezes then
		self.held = nil
		self.corner:PivotTo(self.frame * AWAY)
		return
	end
	local home = Covers.CORNERS[n]
	local dx, dz = at.X - home.x, at.Z - home.z
	local far = math.sqrt(dx * dx + dz * dz)
	local out = math.atan2(home.x, home.z)
	if not self.held and far < GRAB and at.Y < 4 and now - self.jolt > 0.5 then
		self.held = now
		self.ctx.Stage.Sound:Play("rustle", { at = self:_at(at) })
	end
	if self.held then
		if far > Covers.PULL then
			self:_off(now)
			return
		end
		-- In her paws; the whole blanket comes a little way with it.
		local pull = far / Covers.PULL
		self.corner:PivotTo(
			self.frame * C(at.X, 0.6 + 0.5 * abs(sin(now * 11)), at.Z) * A(0, math.atan2(dx, dz), 0)
		)
		local tug = 2.6 * pull * pull
		self.covers[n]:PivotTo(
			self.frame * C(dx / math.max(far, 1) * tug, 0.5 * pull, dz / math.max(far, 1) * tug)
		)
	else
		local beat = math.max(0, sin(now * 5)) * (if now % 2.6 < 1.25 then 1 else 0)
		self.corner:PivotTo(
			self.frame
				* C(home.x, 1.3 * beat, home.z)
				* A(0, out, 0)
				* A(-0.3 * beat, 0, 0.2 * sin(now * 10) * beat)
		)
		local s = now - self.jolt
		local jump = if s < 1.2 then 0.9 * math.exp(-s * 3) * abs(sin(s * 9)) else 0
		self.covers[n]:PivotTo(self.frame * C(0, jump + 0.12 * sin(now * 1.5), 0))
	end
end

function Granny:_hangs(now: number)
	for n, flat in self.flats do
		local hook = Covers.HOOKS[n]
		if flat.doing == "up" then
			local u = clamp((now - flat.since) / FLY, 0, 1)
			local e = u * u * (3 - 2 * u)
			local p = (flat.from :: Vector3):Lerp(hook.Position, e) + Vector3.new(0, 7 * sin(u * math.pi), 0)
			flat.thing:PivotTo(
				self.frame
					* C(p)
					* hook.Rotation
					* A(1.3 * sin(u * math.pi), 2 * math.pi * e, 0.3 * sin(u * 9))
			)
			if u == 1 then
				flat.doing, flat.since = "hangs", now
				self.ctx.Stage.Sound:Play("bounce", { at = self:_at(hook.Position), pitch = 1.3 })
			end
		elseif flat.doing == "hangs" then
			local s = now - flat.since
			local swing = 0.03 * sin(now * 1.3 + n) + 0.45 * math.exp(-s * 2.2) * sin(s * 8)
			flat.thing:PivotTo(self.frame * hook * A(swing, 0, 0))
		elseif flat.doing == "falls" and now > flat.since then
			local u = clamp((now - flat.since) / 0.7, 0, 1)
			local p = hook.Position:Lerp(middle(), u) + Vector3.new(0, 8 * sin(u * math.pi), 0)
			flat.thing:PivotTo(self.frame * C(p) * hook.Rotation * A(-1.5 * u, 5 * u, 0))
			if u == 1 then
				flat.doing = "lies"
				flat.thing:PivotTo(self.frame * AWAY)
				if Covers.left > 0 then
					self.covers[Covers.left]:PivotTo(self.frame * AWAY)
				end
				Covers.left, self.jolt = n, now
				self.covers[n]:PivotTo(self.frame)
				self.ctx.Stage.Sound:Play("poof", { at = self:_at(middle()), pitch = 0.7 + n * 0.06 })
				self.ctx.Stage.Fx:Burst("feathers", self:_at(middle()), { size = 1.5, ground = self.frame.Y })
				if n == MANY then
					self.sneezes = nil
				end
			end
		end
	end
end

-- The three, the bun, and the sneeze.
function Granny:_three(now: number, at: Vector3)
	local ctx, Stage = self.ctx, self.ctx.Stage
	if not self.found then
		return
	end
	local s = now - self.found
	for i, one in self.lost do
		if Covers.left > 0 then
			one.thing:PivotTo(self.frame * AWAY)
			continue
		end
		local up = clamp(s / 0.6 - i * 0.25, 0, 1)
		local p = one.at.Position
		local look = math.atan2(at.X - p.X, at.Z - p.Z)
		local shiver = if s > COLD - 4 then 0.12 * sin(now * 46 + i) else 0
		one.thing:PivotTo(
			self.frame
				* C(
					p.X + shiver,
					-9 * (1 - up) ^ 2 + 2.4 * abs(sin(now * 6 + i)) * clamp(1.4 - s / 5, 0.12, 1),
					p.Z
				)
				* A(0, look, 0)
				* A(0, 0, 0.1 * sin(now * 6 + i * 2))
		)
	end
	if s > 1.6 and not self.baked then
		self.baked = now
		Stage.Sound:Play("bell", { at = self:_at(Vector3.new(0, 8, OVEN.z + 8)) })
		Stage.Sound:Play("pop", { at = self:_at(Vector3.new(0, 8, OVEN.z + 8)) })
	end
	if self.baked and not self.pal then
		local u = clamp((now - self.baked) / 1.1, 0, 1)
		local p = Vector3.new(0, 6, OVEN.z + 11):Lerp(Vector3.new(0, 0, OVEN.z + 21), u)
		p += Vector3.new(0, 8 * sin(u * math.pi), 0)
		self.bun:PivotTo(self.frame * C(p) * A(u * 2 * math.pi, 0, 0))
		if u == 1 then
			self.bun:PivotTo(self.frame * AWAY)
			self.pal = Fellow.new(ctx, "bun", self.frame * C(p), now)
			Stage.Sound:Play("heart", { at = self:_at(p) })
			task.spawn(function()
				ctx.Net:Request("Draw", { kind = "bun" })
			end)
		end
	end
	if s > COLD and not self.sneezes then
		self.sneezes, self.found = now, nil
		Stage.Sound:Voice(self.cave.row.line, "sneeze", { kg = 4000 })
		Stage.Camera:Shake(0.6)
		Stage.Fx:Burst("dust", self:_at(Vector3.new(0, 2, 0)), { size = 5, ground = self.frame.Y })
		for n, flat in self.flats do
			flat.doing, flat.since = "falls", now + 0.35 + n * BACK
		end
		for _, one in self.lost do
			one.thing:PivotTo(self.frame * AWAY)
		end
	end
end

function Granny:Step(now: number, at: Vector3)
	local dt = clamp(now - (self.now or now), 0, 0.1)
	self.now = now
	self:_corner(now, at)
	self:_hangs(now)
	self:_three(now, at)
	if self.pal then
		self.pal:Follow(now, dt, self.frame * at, function(x, z)
			local p = self.frame:PointToObjectSpace(Vector3.new(x, 0, z))
			return self.frame.Y + Covers.height(p.X, p.Z)
		end)
	end
	-- The oven breathes and looks where she is; glad it hops.
	local glad = now - self.glad < 7 or (self.pal ~= nil and now % 9 < 1.4)
	local hop = if glad then 0.9 * abs(sin(now * 7)) else 0
	local place = self.frame
		* OVEN_AT
		* C(0, hop, 0)
		* A(0, clamp(math.atan2(at.X - OVEN.x, at.Z - OVEN.z), -0.5, 0.5) * 0.5, 0.012 * sin(now * 2))
	self.oven:PivotTo(place)
	self.eyes:PivotTo(if glad or now % 4.3 < 0.13 then self.frame * AWAY else place)
	self.smile:PivotTo(if glad then place else self.frame * AWAY)
	self.moon:PivotTo(
		self.frame
			* C(0, 34, 4)
			* A(0.05 * sin(now * 0.7), 0.3 + 0.4 * sin(now * 0.31), 0.06 * sin(now * 0.9))
	)
	self.fire.Brightness = 1.5 + 0.25 * sin(now * 9) + 0.2 * sin(now * 23) + (if glad then 0.8 else 0)
	self.light.Brightness = 3.2
	self.glow.Brightness = 0.9
end

function Granny:Destroy()
	Covers.left = MANY
	if self.pal then
		self.pal:Destroy()
		self.pal = nil
	end
	for _, part in self.own do
		part:Destroy()
	end
	table.clear(self.own)
	table.clear(self.lost)
end

return Granny
