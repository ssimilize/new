--[[
	Pancake: what lives in Aunt Pancake's Hollow (shared/Airs, Kit/airs): the hangar of her weather. Only a picture on each screen.

		Pancake.new(cave) -> den       cave = client/Cave: frame, _put, lit
		den:Step(now, at)              at = where I am, in the frame of the cave
		den:Destroy()

	- Five weathers sit on their pads and want to go out. Whoever comes close has one over her head, and the room is as it is: sunny, or it flashes.
	  Another one, and the first flies home to its pad.
	- Five are waiting: a sunflower for the sun, an umbrella for rain, a puddle for snow (it was a snowman), a robot for lightning, a kite for wind.
	  The wrong one only shakes its head.
	- After the last of them the gate opens: evening over the lagoon, and the weathers fly past in a row.
	- The one she has over her head goes along outside too (server: global.Hills.drawn).
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Airs = require(Hills.Airs)
local Fellow = require(script.Parent.Fellow)
local Inside = require(script.Parent.Inside)

local Pancake = {}
Pancake.__index = Pancake

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -400, 0)
local sin, cos, clamp, abs = math.sin, math.cos, math.clamp, math.abs
local FLY, HOVER, NEAR = 1.4, 1.4, 8.5
local LAMP = {
	Color3.fromRGB(255, 205, 70),
	Color3.fromRGB(80, 160, 255),
	Color3.fromRGB(225, 240, 255),
	Color3.fromRGB(150, 110, 255),
	Color3.fromRGB(90, 235, 190),
}
local SOUND = { "star", "splash", "bell", "thunder", "whoosh" }
-- What each of them is before and after, how large, and how it is glad.
local LOOKS = {
	{ "airs/flower", "airs/flower_up", 1, "petals" },
	{ "airs/brolly", "airs/brolly_up", 1, "splash" },
	{ "airs/puddle", "eggs/hatch3", 2.2, "snow" },
	{ "airs/bot", "airs/bot_up", 1, "sparks" },
	{ "airs/kite", nil, 1, "stars" },
}

function Pancake.new(cave: any): any
	local ctx, frame = cave.ctx, cave.frame
	local self = setmetatable({
		ctx = ctx,
		cave = cave,
		frame = frame,
		own = {},
		airs = {},
		guests = {},
		served = 0,
		wide = 0, -- how far the gate is open
		flash = 0,
		swap = 0,
	}, Pancake)
	local function put(name: string, at: CFrame, options: any?): any
		return cave:_put(name, at, options)
	end
	for _, name in { "shell", "floor", "frame", "sky" } do
		put("airs/" .. name, C())
	end
	self.doors = { put("airs/door1", C(0, 0, Airs.GATE.z)), put("airs/door2", C(0, 0, Airs.GATE.z)) }
	local holder = Inside.holder(frame)
	table.insert(self.own, holder)
	for i, pad in Airs.PADS do
		put("airs/pad", C(pad.x, 0, pad.z), { colour = LAMP[i] })
		self.airs[i] = {
			i = i,
			kind = pad.kind,
			home = Vector3.new(pad.x, Airs.PAD.high + HOVER, pad.z),
			at = Vector3.new(pad.x, Airs.PAD.high + HOVER, pad.z),
			yaw = 0,
			doing = "rest",
			since = -9,
			thing = put("airs/" .. pad.kind, AWAY),
		}
	end
	for n, row in Airs.GUESTS do
		local look = LOOKS[row.want]
		local at = C(row.x, 0, row.z) * A(0, math.rad(row.turn), 0)
		self.guests[n] = {
			row = row,
			at = at,
			look = look,
			thing = put(look[1], at),
			up = look[2] and put(look[2], AWAY, { scale = look[3] }),
			shook = -9,
		}
	end
	for _, row in Airs.Crumbs do
		put(row[1], C(row[2], 0, row[3]) * A(0, math.rad(row[4]), 0), { scale = row[5] })
	end
	self.sun = Inside.beam(holder, frame * Vector3.new(0, 38, 8), 70, 150, Color3.fromRGB(255, 244, 222))
	self.dusk = Inside.lamp(holder, frame * Vector3.new(0, 13, -40), 60, Color3.fromRGB(255, 160, 120))
	self.air = Inside.lamp(holder, frame * Vector3.new(0, 22, 4), 80, Color3.new(1, 1, 1))
	return self
end

function Pancake:_at(p: Vector3): Vector3
	return (self.frame * C(p)).Position
end

function Pancake:_takes(one: any, now: number)
	local ctx, Stage = self.ctx, self.ctx.Stage
	local old = self.mine
	if old then
		old.at, old.from = self.frame:PointToObjectSpace(self.pal.at), nil
		old.doing, old.since = "back", now
		self.pal:Destroy()
	end
	one.doing, one.since = "mine", now
	one.thing:PivotTo(self.frame * AWAY)
	self.mine, self.swap = one, now + 1.2
	self.pal = Fellow.new(ctx, one.kind, self.frame * C(one.at), now)
	Stage.Sound:Play(SOUND[one.i], { at = self:_at(one.at), volume = 0.7 })
	Stage.Sound:Play("giggle", { at = self:_at(one.at), pitch = 1.2 })
	Stage.Fx:Burst(self.pal.row.rain, self:_at(one.at), { size = 2, ground = self.frame.Y })
	task.spawn(function()
		ctx.Net:Request("Draw", { kind = one.kind })
	end)
end

function Pancake:_airs(now: number, dt: number, at: Vector3)
	for i, one in self.airs do
		local s = now - one.since
		if one.doing == "mine" then
			continue
		elseif one.doing == "rest" then
			local dx, dz = at.X - one.home.X, at.Z - one.home.Z
			local far = math.sqrt(dx * dx + dz * dz)
			if far < Airs.PAD.r and at.Y < 9 and now > self.swap then
				self:_takes(one, now)
				continue
			end
			-- It hops when somebody comes: me, me.
			local keen = clamp((22 - far) / 12, 0, 1)
			one.at = one.home
				+ Vector3.new(0, 0.4 * sin(now * 1.7 + i) + 2.4 * keen * abs(sin(now * 5 + i)), 0)
			one.yaw += ((if far < 26 then math.atan2(dx, dz) else 0.5 * sin(now * 0.4 + i)) - one.yaw) * math.min(
				1,
				dt * 4
			)
			if self.open and now < self.open + 22 then
				one.doing, one.since, one.from = "show", now, one.at
			end
		elseif one.doing == "back" then
			one.from = one.from or one.at
			local u = clamp(s / FLY, 0, 1)
			one.at = one.from:Lerp(one.home, u * u * (3 - 2 * u)) + Vector3.new(0, 8 * sin(u * math.pi), 0)
			if u == 1 then
				one.doing, one.since = "rest", now
			end
		elseif one.doing == "show" then
			-- Past the gate and round the room, one behind the other; when it is over they want to be asked again.
			local a = -math.pi / 2 + (now - self.open) * 0.9 - i * 0.42
			local to = Vector3.new(cos(a) * 34, 25 + 4 * sin(a * 2 + 1), sin(a) * 30)
			one.at = one.from:Lerp(to, clamp(s / 2, 0, 1))
			one.yaw = -a
			if now > self.open + 22 then
				one.doing, one.since, one.from = "back", now, one.at
			end
		end
		local spin = if one.kind == "wind" then 0.5 * sin(now * 3) else 0
		one.thing:PivotTo(
			self.frame * C(one.at) * A(0, one.yaw + spin, 0.07 * sin(now * 2.1 + i)) * C(0, -0.6, 0)
		)
	end
end

function Pancake:_serves(n: number, one: any, now: number)
	local Stage = self.ctx.Stage
	local at = self:_at(one.at.Position + Vector3.new(0, 7, 0))
	one.done = now
	self.served += 1
	self.cave.lit = now
	if one.up then
		one.thing:PivotTo(self.frame * AWAY)
	end
	Stage.Sound:Play(SOUND[one.row.want], { at = at })
	Stage.Sound:Play("pop", { at = at, pitch = 0.8 + n * 0.08 })
	Stage.Fx:Burst(one.look[4], at, { size = 4, ground = self.frame.Y })
	Stage.Fx:Burst("sparkle", at, { size = 2.5 })
	if self.served == #self.guests then
		self.opens = now + 1.8
	end
end

function Pancake:_guests(now: number, at: Vector3)
	for n, one in self.guests do
		local row = one.row
		local far = math.sqrt((at.X - row.x) ^ 2 + (at.Z - row.z) ^ 2)
		if not one.done and self.mine and far < NEAR and now - self.mine.since > 0.6 then
			if self.mine.i == row.want then
				self:_serves(n, one, now)
			elseif now - one.shook > 3 then
				one.shook = now
				self.ctx.Stage.Sound:Play("squeak", { at = self:_at(one.at.Position), pitch = 0.6 })
			end
		end
		if not one.done then
			local s = now - one.shook
			local shakes = if s < 1 then 0.35 * sin(s * 18) * (1 - s) else 0.015 * sin(now * 1.1 + n)
			if one.up then
				one.thing:PivotTo(self.frame * one.at * A(0, shakes, 0))
			else -- the kite lies on its back and flaps a little
				one.thing:PivotTo(
					self.frame * one.at * C(0, 0.5, 0) * A(-math.pi / 2 + 0.05 * abs(sin(now * 2)), 0, shakes)
				)
			end
			continue
		end
		local s = now - one.done
		local grows = clamp(s / 0.45, 0, 1)
		local bounce = 1.6 * math.exp(-s * 3) * abs(sin(s * 9))
		local dance = 0.09 * sin(now * 3.4 + n)
		if row.want == 2 then -- open at last: it floats and turns
			one.up:PivotTo(
				self.frame
					* one.at
					* C(0, bounce + 3 * grows + 0.8 * sin(now * 1.5), 0)
					* A(dance, now * 0.8, dance)
			)
		elseif row.want == 5 then
			local up = clamp(s / 2.5, 0, 1)
			local a = now * 0.5
			one.thing:PivotTo(
				self.frame
					* C(
						row.x + (cos(a) * 9 - 6) * up,
						1 + 25 * up * (2 - up) + 1.5 * sin(now * 1.3),
						row.z + sin(a * 1.4) * 6 * up
					)
					* A(0, math.rad(row.turn) + 0.4 * sin(a), 0)
					* A(-math.pi / 2 * (1 - up) - 0.2 * up, 0, 0.25 * sin(now * 1.7))
			)
		else
			one.up:PivotTo(self.frame * one.at * C(0, bounce - 3 * (1 - grows), 0) * A(0, dance * 2, dance))
		end
	end
end

function Pancake:Step(now: number, at: Vector3)
	local dt = clamp(now - (self.now or now), 0, 0.1)
	local Stage = self.ctx.Stage
	self.now = now
	if self.opens and now > self.opens and not self.open then
		self.open, self.cave.lit = now, now
		local gate = self:_at(Vector3.new(0, 14, Airs.GATE.z + 3))
		Stage.Sound:Play("creak", { at = gate, pitch = 0.6 })
		Stage.Sound:Play("cheer", { at = gate })
		Stage.Sound:Voice(self.cave.row.line, "happy", { kg = 3000 })
		Stage.Fx:Burst("feathers", gate, { size = 5, ground = self.frame.Y })
		Stage.Camera:Shake(0.15)
	end
	self:_airs(now, dt, at)
	self:_guests(now, at)
	if self.pal then
		self.pal:Follow(now, dt, self.frame * at, function(x, z)
			local p = self.frame:PointToObjectSpace(Vector3.new(x, 0, z))
			return self.frame.Y + Airs.height(p.X, p.Z)
		end)
	end
	-- The gate: a hand's breadth is always open, and it draws.
	self.wide += ((if self.open then 1 else 0.05 + 0.02 * sin(now * 0.9)) - self.wide) * math.min(1, dt * 1.3)
	for i, wing in self.doors do
		wing:PivotTo(self.frame * C((i * 2 - 3) * Airs.GATE.wide * 0.46 * self.wide, 0, Airs.GATE.z))
	end
	-- As the weather is that she has with her.
	local kind = self.mine and self.mine.i or 0
	if kind == 4 and now > (self.bolt or 0) then
		self.bolt = now + 2.4 + 1.6 * abs(sin(now * 3))
		self.flash = 1
		Stage.Sound:Play("thunder", { at = self:_at(at), volume = 0.25, pitch = 1.4 })
	end
	self.flash = math.max(0, self.flash - dt * 3)
	local tone = if kind == 0 then Color3.new(1, 1, 1) else LAMP[kind]
	self.air.Color = self.air.Color:Lerp(tone, math.min(1, dt * 2))
	self.air.Brightness = (if kind == 1 then 1.6 else 0.9) + 2.5 * self.flash
	local sunny = if kind == 1 then 3.8 elseif kind == 2 or kind == 4 then 1.7 else 2.8
	self.sun.Brightness += (sunny - self.sun.Brightness) * math.min(1, dt * 2)
	self.dusk.Brightness = 0.4 + 2.2 * self.wide
end

function Pancake:Destroy()
	if self.pal then
		self.pal:Destroy()
		self.pal = nil
	end
	for _, part in self.own do
		part:Destroy()
	end
	table.clear(self.own)
	table.clear(self.airs)
	table.clear(self.guests)
end

return Pancake
