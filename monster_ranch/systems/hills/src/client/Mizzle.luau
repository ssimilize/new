--[[
	Mizzle: what lives in her Hollow (shared/Wash, Kit/suds): clouds are washed here. Only a picture on each screen.

		Mizzle.new(cave) -> den        cave = client/Cave: frame, _put, lit
		den:Step(now, at)              at = where I am, in the frame of the cave
		den:Destroy()

	- Five lambs stand about, grey and in no good mood. Whoever comes close is followed. In front of the machine the lamb jumps in by itself: the
	  door shuts, everything goes round, out it flies, clean, onto a peg, and rains what it likes. With each of them the rainbow comes up a fifth.
	- The machine has always eaten one sock of two, and looks at the ceiling when somebody asks. After the last lamb it has to burp.
	- Whoever climbs over its tongue into the drum is washed too, and spat out with foam.
	- Out of the puddles it rains upwards. Whoever stands in one for a moment is in the next drop, falls to the ceiling and drops out of it.
	- The buttons of the lining are sewn on tight: whoever runs into the quilt under one is thrown back into the room, each with a note of its own.
	- Under a clean one, for a moment: it lets go of the rope and comes along, also outside (server: global.Hills.drawn).
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Wash = require(Hills.Wash)
local Inside = require(script.Parent.Inside)
local Fellow = require(script.Parent.Fellow)

local Mizzle = {}
Mizzle.__index = Mizzle

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -400, 0)
local sin, cos, clamp, abs = math.sin, math.cos, math.clamp, math.abs
local M, MAT, MANY, ROOF = Wash.MACHINE, Wash.MAT, #Wash.LAMBS, Wash.ROOF
local HOP, WASH, FLY = 0.9, 2.8, 1.5 -- seconds: into the drum, in it, out to the peg
local OPEN = math.rad(-115)
local WAIT = 0.8 -- under a clean one
local SOCK = 0.9
local DROPS, RISE = 6, 13 -- drops that fall up at one time, studs a second
local STAND, UP = 0.7, 58 -- seconds in a puddle until the drop has her; how fast it falls up with her
local NOTES = { 1, 9 / 8, 5 / 4, 3 / 2, 5 / 3, 2 } -- up one half of the wall, down the other

function Mizzle.new(cave: any): any
	local ctx, frame = cave.ctx, cave.frame
	local self = setmetatable({
		ctx = ctx,
		cave = cave,
		frame = frame,
		own = {},
		lambs = {},
		clean = 0,
		spin = 0, -- how fast the drum goes, and how far it has gone
		turned = 0,
		door = 0, -- 0 open, 1 shut
		bow = 0,
		mine = 0, -- seconds I have been in the drum
		under = 0,
		sock = "eaten",
	}, Mizzle)
	local function put(name: string, at: CFrame, options: any?): any
		return cave:_put("suds/" .. name, at, options)
	end
	self.drops, self.wet, self.sprung = {}, 0, -9
	for i = 1, DROPS do
		self.drops[i] = { thing = put("drop", AWAY), from = i % #Wash.PUDDLES + 1, y = i / DROPS * ROOF }
	end
	self.bubble = put("bubble", AWAY)
	for _, name in { "walls", "seams", "roof", "floor", "tongue", "ropes" } do
		put(name, C())
	end
	self.body, self.eyes = put("machine", C(0, 0, M.z)), put("eyes", C(0, 0, M.z))
	self.busy = put("eyes_busy", AWAY)
	self.drum, self.lid = put("drum", C(0, M.y, M.z)), put("door", C(-M.hinge, M.y, M.z))
	self.rainbow = put("rainbow", AWAY)
	for i, row in Wash.LAMBS do
		self.lambs[i] = {
			i = i,
			grey = put("grey", AWAY),
			thing = put("lamb" .. i, AWAY),
			kind = "lamb" .. i,
			at = Vector3.new(row.x, Wash.height(row.x, row.z), row.z),
			yaw = math.rad(row.turn),
			doing = "sulk",
			since = -9,
			pace = 0,
			next = 0,
		}
	end
	self.socks = { put("sock", AWAY, { scale = SOCK }), put("sock", AWAY, { scale = SOCK }) }
	for _, row in Wash.Crumbs do
		cave:_put(
			row[1],
			C(row[2], Wash.height(row[2], row[3]) - 0.1, row[3]) * A(0, math.rad(row[4]), 0),
			{ scale = row[5] }
		)
	end
	local holder = Inside.holder(frame)
	table.insert(self.own, holder)
	self.sun = Inside.beam(holder, frame * Vector3.new(2, 33, 6), 62, 124, Color3.fromRGB(255, 244, 226))
	self.warm = Inside.lamp(holder, frame * Vector3.new(0, 13, M.z + 14), 44, Color3.fromRGB(255, 200, 150))
	self.soft = Inside.lamp(holder, frame * Vector3.new(0, 24, -6), 70, Color3.fromRGB(190, 200, 255))
	return self
end

function Mizzle:_at(p: Vector3): Vector3
	return (self.frame * C(p)).Position
end

function Mizzle:_go(one: any, doing: string, now: number)
	one.doing, one.since, one.from = doing, now, one.at
end

-- Only one is washed at a time.
function Mizzle:_washes(): any
	for _, one in self.lambs do
		if one.doing == "hop" or one.doing == "wash" then
			return one
		end
	end
	return nil
end

-- Close to the mat before the machine?
local function near(p: Vector3, far: number): boolean
	return (p.X - MAT.x) ^ 2 + (p.Z - MAT.z) ^ 2 < far * far
end

local function turn(one: any, want: number, share: number)
	one.yaw += ((want - one.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, share)
end

function Mizzle:_grey(one: any, now: number, dt: number, at: Vector3)
	local Stage = self.ctx.Stage
	local s = now - one.since
	local hop, lean = 0, 0
	if one.doing == "sulk" then
		local dx, dz = at.X - one.at.X, at.Z - one.at.Z
		local far = math.sqrt(dx * dx + dz * dz)
		if far < 16 then -- it looks away first
			turn(one, math.atan2(dx, dz) + (if far > 9 then 1.2 else 0), dt * 3)
		end
		if far < 5.5 then
			self:_go(one, "follow", now)
			Stage.Sound:Play("squeak", { at = self:_at(one.at), pitch = 0.6 + one.i * 0.07 })
		end
		lean = 0.04 * sin(now * 1.4 + one.i * 2)
	elseif one.doing == "follow" then
		-- One behind the other.
		local before = at
		for _, other in self.lambs do
			if other ~= one and other.doing == "follow" and other.since < one.since then
				if before == at or other.since > (before :: any).since then
					before = other
				end
			end
		end
		local to = if before == at then at else (before :: any).at
		local way = Vector3.new(to.X - one.at.X, 0, to.Z - one.at.Z)
		local far = way.Magnitude
		local want = if far > 7 then math.min(60, (far - 7) * 3.4) else 0
		one.pace += (want - one.pace) * math.min(1, dt * 7)
		if far > 0.5 then
			local step = one.at + way.Unit * math.min(one.pace * dt, far)
			local x, z = Wash.push(step.X, step.Z, 3)
			one.at = Vector3.new(x, Wash.height(x, z), z)
			turn(one, math.atan2(way.X, way.Z), dt * 7)
		end
		hop = 1.6 * abs(sin(now * 8 + one.i)) * clamp(one.pace / 12, 0, 1)
		lean = 0.1 * sin(now * 8 + one.i) * clamp(one.pace / 12, 0, 1)
		if
			(near(one.at, MAT.r + 5) or (near(at, MAT.r + 5) and far < 12)) -- she waits before it, or it does
			and not self:_washes()
			and self.mine == 0
			and self.door < 0.1
			and s > 0.6
		then
			self:_go(one, "hop", now)
			Stage.Sound:Play("whoosh", { at = self:_at(one.at) })
		end
	elseif one.doing == "hop" then
		local u = clamp(s / HOP, 0, 1)
		one.at = one.from:Lerp(Vector3.new(0, M.y - 6, M.z - 6), u) + Vector3.new(0, 9 * sin(u * math.pi), 0)
		turn(one, math.pi, dt * 8)
		if u == 1 then
			self:_go(one, "wash", now)
			Stage.Sound:Play("splash", { at = self:_at(Vector3.new(0, M.y, M.z)) })
		end
	elseif one.doing == "wash" then
		-- Up at one side, down with a thump, as washing goes.
		local a = self.turned * 0.9
		one.at = Vector3.new(sin(a) * 4, M.y - 3 - cos(a) * 3, M.z - 6)
		lean = a
		if s > WASH then
			self:_go(one, "fly", now)
			self.clean += 1
			self.cave.lit = now
			local mouth = self:_at(Vector3.new(0, M.y, M.z + 4))
			Stage.Sound:Play("pop", { at = mouth, pitch = 0.8 + self.clean * 0.1 })
			Stage.Fx:Burst("bubbles", mouth, { size = 4 })
			Stage.Fx:Burst(Wash.LAMBS[one.i].rain, mouth, { size = 3, ground = self.frame.Y })
			one.grey:PivotTo(self.frame * AWAY)
			if self.clean == MANY then
				self.burp = now + 2.2
			end
			return
		end
	end
	one.grey:PivotTo(
		self.frame
			* C(one.at + Vector3.new(0, hop, 0))
			* A(0, one.yaw, 0)
			* C(0, if one.doing == "wash" then 4 else 0, 0)
			* A(0, 0, lean)
			* C(0, if one.doing == "wash" then -4 else 0, 0)
	)
end

function Mizzle:_white(one: any, now: number, dt: number, at: Vector3)
	local Stage = self.ctx.Stage
	local s, peg = now - one.since, Wash.PEGS[one.i]
	local home = Vector3.new(peg.x, peg.y - 4, peg.z)
	if one.doing == "fly" then
		local u = clamp(s / FLY, 0, 1)
		local e = 1 - (1 - u) ^ 2
		one.at = Vector3.new(0, M.y - 4, M.z + 2):Lerp(home, e) + Vector3.new(0, 9 * sin(u * math.pi), 0)
		one.yaw = u * 4 * math.pi
		one.thing:PivotTo(self.frame * C(one.at) * A(0, one.yaw, 0))
		if u == 1 then
			self:_go(one, "hang", now)
			one.next = now + 0.5
			Stage.Sound:Play("bell", { at = self:_at(home), pitch = 0.8 + one.i * 0.15 })
		end
		return
	elseif one.doing == "back" then -- somebody else has taken its place
		local u = clamp(s / FLY, 0, 1)
		one.at = one.from:Lerp(home, u * u * (3 - 2 * u)) + Vector3.new(0, 6 * sin(u * math.pi), 0)
		if u == 1 then
			self:_go(one, "hang", now)
		end
	elseif one.doing == "hang" then
		one.at = home
	end
	turn(one, math.atan2(at.X - one.at.X, at.Z - one.at.Z) * 0.6, dt * 2)
	local swing = 0.12 * sin(now * 1.6 + one.i) + (if s < 2 then 0.5 * math.exp(-s * 2.4) * sin(s * 9) else 0)
	one.thing:PivotTo(
		self.frame * C(one.at + Vector3.new(0, 7.6, 0)) * A(0, 0, swing) * A(0, one.yaw, 0) * C(0, -7.6, 0)
	)
	if now > one.next then
		one.next = now + 1.1 + one.i * 0.17
		Stage.Fx:Burst(Wash.LAMBS[one.i].rain, self:_at(one.at), { size = 1.1, ground = self.frame.Y })
	end
end

-- Whoever waits under a clean one has a friend.
function Mizzle:_takes(now: number, dt: number, at: Vector3)
	local best
	for _, one in self.lambs do
		if
			one.doing == "hang"
			and now - one.since > 1
			and (at.X - one.at.X) ^ 2 + (at.Z - one.at.Z) ^ 2 < 5 * 5
		then
			best = one
		end
	end
	self.under = if best and best == self.wants then self.under + dt else 0
	self.wants = best
	if not best or self.under < WAIT then
		return
	end
	local ctx = self.ctx
	self.under = 0
	if self.pal then -- the one before goes back to its peg
		local old = self.palOf
		old.at = self.frame:PointToObjectSpace(self.pal.at)
		self:_go(old, "back", now)
		self.pal:Destroy()
	end
	best.doing, self.palOf = "gone", best
	best.thing:PivotTo(self.frame * AWAY)
	self.pal = Fellow.new(ctx, best.kind, self.frame * C(best.at), now)
	ctx.Stage.Sound:Play("heart", { at = self:_at(best.at) })
	ctx.Stage.Fx:Burst("hearts", self:_at(best.at), { size = 2 })
	task.spawn(function()
		ctx.Net:Request("Draw", { kind = best.kind })
	end)
end

-- Into the drum on her own feet.
function Mizzle:_me(now: number, dt: number, at: Vector3)
	if Wash.drum(at.X, at.Z) and at.Y < M.y + 4 and not self:_washes() then
		if self.mine == 0 then
			self.ctx.Stage.Sound:Play("splash", { at = self:_at(at) })
		end
		self.mine += dt
		if self.mine > 1.9 then
			local out = self:_at(Vector3.new(0, M.y, M.z + 3))
			local way = self.frame:VectorToWorldSpace(Vector3.new(0, 0, 46))
			self.ctx:Get("Mount"):Fling(44, way.X, way.Z)
			self.ctx.Stage.Sound:Play("pop", { at = out })
			self.ctx.Stage.Fx:Burst("bubbles", out, { size = 5 })
			self.ctx.Stage.Fx:Burst("sparkle", out, { size = 3 })
			self.mine, self.spat = 0, now
		end
	else
		self.mine = 0
	end
end

-- It rains upwards here.
function Mizzle:_rain(now: number, dt: number, at: Vector3)
	local Stage = self.ctx.Stage
	for i, one in self.drops do
		one.y += RISE * dt * (0.5 + one.y / ROOF) -- it falls: faster and faster
		if one.y > ROOF - 1 then
			local spot = Wash.PUDDLES[one.from]
			Stage.Fx:Burst(
				"splash",
				self:_at(Vector3.new(one.x or spot.x, ROOF - 3, one.z or spot.z)),
				{ size = 0.8 }
			)
			one.from = one.from % #Wash.PUDDLES + 1
			one.y, one.x = 0.4, nil
		end
		local spot = Wash.PUDDLES[one.from]
		if not one.x then
			local a = now * 2.4 + i * 1.7
			one.x, one.z = spot.x + cos(a) * spot.r * 0.55, spot.z + sin(a) * spot.r * 0.4
		end
		local grown = clamp(one.y / 2.5, 0.2, 1)
		-- The tip behind it, so it points down.
		one.thing:PivotTo(
			self.frame
				* C(one.x + 0.3 * sin(now * 3 + i), one.y + 1.05 * grown, one.z)
				* A(math.pi, 0, 0.1 * sin(now * 4 + i))
		)
	end
	local ride = self.ride
	if ride then
		local s = now - ride
		if s > 0.35 and (at.Y > ROOF - 9 or at.Y < 1.5 or s > 2.4) then
			self.ride, self.wet = nil, -2 -- dry herself first
			self.bubble:PivotTo(self.frame * AWAY)
			Stage.Sound:Play("pop", { at = self:_at(at), pitch = 1.3 })
			Stage.Fx:Burst("splash", self:_at(at), { size = 3, ground = self.frame.Y })
			Stage.Fx:Burst("sparkle", self:_at(at), { size = 2 })
		else
			self.bubble:PivotTo(
				self.frame * C(at + Vector3.new(0, 2.2, 0)) * A(math.pi, now * 2, 0.08 * sin(now * 15))
			)
		end
		return
	end
	local n = Wash.puddle(at.X, at.Z)
	local Mount = self.ctx:Get("Mount")
	if n and at.Y < 3 and Mount:Size() == 0 then
		if self.wet == 0 then
			Stage.Sound:Play("bubble", { at = self:_at(at), pitch = 0.9 })
		end
		self.wet += dt
		if self.wet > STAND then
			self.ride, self.cave.lit = now, now
			Mount:Fling(UP)
			Stage.Sound:Play("bubble", { at = self:_at(at), pitch = 1.4 })
			Stage.Fx:Burst("bubbles", self:_at(at), { size = 3 })
		end
	else
		self.wet = math.min(0, self.wet + dt)
	end
end

function Mizzle:_buttons(now: number, at: Vector3)
	local n = Wash.button(at.X, at.Z)
	if not n or at.Y > Wash.BUTTON.y + 3 or now - self.sprung < 0.8 then
		return
	end
	local Stage = self.ctx.Stage
	self.sprung = now
	local a = (n - 0.5) / Wash.BUTTON.many * 2 * math.pi
	local spot = self:_at(Vector3.new(cos(a) * 55, Wash.BUTTON.y, sin(a) * 55))
	local way = self.frame:VectorToWorldSpace(Vector3.new(-cos(a) * 40, 0, -sin(a) * 40))
	self.ctx:Get("Mount"):Fling(36, way.X, way.Z)
	Stage.Sound:Play("bounce", { at = spot, pitch = 1.1 })
	Stage.Sound:Play("bell", { at = spot, pitch = NOTES[if n <= 6 then n else 13 - n] })
	Stage.Fx:Burst("sparkle", spot, { size = 2.6 })
end

function Mizzle:_machine(now: number, dt: number)
	local Stage = self.ctx.Stage
	local inside = self:_washes()
	local washing = inside ~= nil and inside.doing == "wash"
	local on = washing or self.mine > 0
	local soon = washing and now - inside.since > WASH - 0.25
	self.door = clamp(self.door + dt * (if washing and not soon then 4 else -7), 0, 1)
	self.spin += ((if on then 9 else 0.25) - self.spin) * math.min(1, dt * 3)
	self.turned += self.spin * dt
	if on ~= self.on then
		self.on = on
		self.eyes:PivotTo(self.frame * AWAY)
		self.busy:PivotTo(self.frame * AWAY)
	end
	if on and now > (self.thump or 0) then
		self.thump = now + 0.55
		Stage.Sound:Play("thud", { at = self:_at(Vector3.new(0, 4, M.z)), volume = 0.5 })
		Stage.Fx:Burst("bubbles", self:_at(Vector3.new(sin(now * 5) * 12, M.tall, M.z + 1)), { size = 2 })
	end
	-- Before the burp it holds its breath and gets fat; then it is thin for a moment.
	local puff = 0
	if self.burp then
		local s = now - self.burp
		puff = if s < -1.2 then 0 elseif s < 0 then (s + 1.2) / 1.2 else -math.exp(-s * 4) * cos(s * 16) * 0.8
	end
	local shake = if on then 1 else math.max(0, puff) * 0.5
	local place = C(0, abs(sin(now * 11)) * 0.7 * shake, M.z + 0.5 * puff)
		* A(0.05 * puff, 0, 0.022 * sin(now * 22) * shake + 0.008 * sin(now * 1.3))
	self.body:PivotTo(self.frame * place)
	-- It has an eye on her, always. Whoever stands under the lonely sock makes it look at the ceiling: it knows nothing.
	local a, me = Wash.PEGS[6], self.me
	local asked = self.sock == "eaten" and (me.X - a.x) ^ 2 + (me.Z - a.z) ^ 2 < 9 * 9
	self.guilt = (self.guilt or 0) + ((if asked then 1 else 0) - (self.guilt or 0)) * math.min(1, dt * 5)
	local look = clamp(me.X / 40, -1, 1) * 0.45 * (1 - 2 * self.guilt)
	if on then
		self.busy:PivotTo(self.frame * place)
	else
		self.eyes:PivotTo(self.frame * place * C(look, 0.2 * sin(now * 0.9) + 0.55 * self.guilt, 0))
	end
	self.drum:PivotTo(self.frame * place * C(0, M.y, 0) * A(0, 0, self.turned))
	self.lid:PivotTo(
		self.frame * place * C(-M.hinge, M.y, 0.6) * A(0, OPEN * (1 - self.door) + 0.04 * sin(now * 1.1), 0)
	)
	self.warm.Brightness = if on then 1.6 + 0.5 * sin(now * 12) else 1
end

-- One hangs there and looks at the empty peg beside it.
function Mizzle:_pair(now: number)
	local a, b = Wash.PEGS[6], Wash.PEGS[7]
	local Stage = self.ctx.Stage
	if self.burp and now > self.burp and self.sock == "eaten" then
		self.sock, self.flew = "fly", now
		local mouth = self:_at(Vector3.new(0, M.y, M.z + 4))
		Stage.Sound:Voice(self.cave.row.line, "happy", { kg = 900, at = mouth })
		Stage.Sound:Play("pop", { at = mouth, pitch = 0.5 })
		Stage.Fx:Burst("bubbles", mouth, { size = 6 })
		Stage.Camera:Shake(0.2)
	end
	local function hang(peg: any, yaw: number, swing: number): CFrame
		return C(peg.x, peg.y + 3.6, peg.z) * A(0, 0, swing) * A(0, yaw, 0) * C(0, -6.4 * SOCK, 0)
	end
	local together = self.sock == "home"
	local dance = if together then 0.22 * sin(now * 5) else 0.05 * sin(now * 1.2)
	self.socks[1]:PivotTo(self.frame * hang(a, if together then 0.5 else 1.25, dance))
	if self.sock == "fly" then
		local u = clamp((now - self.flew) / 1.8, 0, 1)
		local p = Vector3.new(0, M.y, M.z + 4):Lerp(Vector3.new(b.x, b.y - 2.2, b.z), u)
		self.socks[2]:PivotTo(
			self.frame * C(p + Vector3.new(0, 13 * sin(u * math.pi), 0)) * A(u * 6 * math.pi, 0, 0)
		)
		if u == 1 then
			self.sock, self.cave.lit = "home", now
			local at = self:_at(Vector3.new((a.x + b.x) / 2, a.y, a.z + 1))
			Stage.Sound:Play("star", { at = at })
			Stage.Sound:Play("cheer", { at = at })
			Stage.Fx:Burst("hearts", at, { size = 4 })
		end
	elseif together then
		self.socks[2]:PivotTo(self.frame * hang(b, -0.5, -dance))
	end
end

function Mizzle:Step(now: number, at: Vector3)
	local dt = clamp(now - (self.now or now), 0, 0.1)
	self.now, self.me = now, at
	self:_me(now, dt, at)
	self:_rain(now, dt, at)
	self:_buttons(now, at)
	for _, one in self.lambs do
		if one.doing == "sulk" or one.doing == "follow" or one.doing == "hop" or one.doing == "wash" then
			self:_grey(one, now, dt, at)
		elseif one.doing ~= "gone" then
			self:_white(one, now, dt, at)
		end
	end
	self:_machine(now, dt)
	self:_takes(now, dt, at)
	self:_pair(now)
	if self.pal then
		self.pal:Follow(now, dt, self.frame * at, function(x, z)
			local p = self.frame:PointToObjectSpace(Vector3.new(x, 0, z))
			return self.frame.Y + Wash.height(p.X, p.Z)
		end)
	end
	-- The rainbow, a fifth higher with each.
	local want = self.clean / MANY
	self.bow += (want - self.bow) * math.min(1, dt * 1.4)
	local all = self.sock == "home"
	self.rainbow:PivotTo(
		self.frame * C(0, -46 * (1 - self.bow) + (if all then 0.5 * sin(now * 3) else 0), -21)
	)
	self.sun.Brightness = 3 + 1.2 * self.bow
	self.soft.Brightness = 0.7 + 0.5 * self.bow
end

function Mizzle:Destroy()
	if self.pal then
		self.pal:Destroy()
		self.pal = nil
	end
	for _, part in self.own do
		part:Destroy()
	end
	table.clear(self.own)
	table.clear(self.lambs)
end

return Mizzle
