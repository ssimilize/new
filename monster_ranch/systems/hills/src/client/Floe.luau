--[[
	Floe: what lives in Uncle Floe's Hollow (shared/Eggs, Kit/eggs). Only a picture on each screen.

		Floe.new(cave) -> den        cave = client/Cave: frame, _put, lit
		den:Step(now, at)            at = where I am, in the frame of the cave
		den:Destroy()

	- Six eggs that somebody has forgotten. Whoever climbs on one and sits still keeps it warm: it glows, it rocks, it cracks, and somebody comes out
	  who was not expected. A cold one goes to sleep again, slowly.
	- They go after her one behind the other, as penguins do. When all six are there they run to the rocking chair nobody has ever sat in, and it rocks.
	- The one that hatched last comes along, also outside (server: global.Hills.drawn).
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Eggs = require(Hills.Eggs)
local Fellow = require(script.Parent.Fellow)
local Inside = require(script.Parent.Inside)

local Floe = {}
Floe.__index = Floe

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -400, 0)
local sin, clamp, abs = math.sin, math.clamp, math.abs
local MANY, CHAIR = #Eggs.List, Eggs.CHAIR
local LEAP, GAP = 1, 4.2 -- seconds up onto the chair; studs between two in the line
local SHELL = { 0x7BC8EE, 0xFFFDF6, 0x7BB6F2, 0xE8707C, 0xFFE16B, 0xFF9DBA }

function Floe.new(cave: any): any
	local ctx, frame = cave.ctx, cave.frame
	local self = setmetatable({
		ctx = ctx,
		cave = cave,
		frame = frame,
		own = {},
		eggs = {},
		line = {}, -- who goes after her, in the order they came
		trail = {},
		rock = 0,
	}, Floe)
	table.clear(Eggs.open)
	local function put(name: string, at: CFrame, options: any?): any
		return cave:_put("eggs/" .. name, at, options)
	end
	put("dome", C())
	put("floor", C())
	self.lantern, self.flame =
		put("lantern", C(0, 34, 2), { scale = 1.2 }), put("flame", C(0, 34, 2), { scale = 1.2 })
	self.chair = put("chair", C(CHAIR.x, 0, CHAIR.z))
	local holder = Inside.holder(frame)
	table.insert(self.own, holder)
	for i, row in Eggs.List do
		local at = C(row.x, 0, row.z) * A(0, math.rad(row.turn), 0)
		put("nest", at * A(0, i, 0))
		self.eggs[i] = {
			at = at,
			egg = put("egg" .. i, at * C(0, 0.6, 0)),
			crack = put("crack", AWAY),
			shell = put(
				"shell",
				AWAY,
				{ colour = Color3.fromRGB(SHELL[i] // 65536, SHELL[i] // 256 % 256, SHELL[i] % 256) }
			),
			who = put("hatch" .. i, AWAY),
			warm = 0,
			lamp = Inside.lamp(holder, frame * Vector3.new(row.x, 9, row.z), 17, Inside.warm),
		}
	end
	for _, row in Eggs.Crumbs do
		cave:_put(row[1], C(row[2], 0, row[3]) * A(0, math.rad(row[4]), 0), { scale = row[5] })
	end
	self.sun = Inside.beam(holder, frame * Vector3.new(0, 26, 4), 66, 150, Color3.fromRGB(255, 206, 140))
	self.glow = Inside.lamp(holder, frame * Vector3.new(0, 20, -6), 74, Color3.fromRGB(190, 200, 255))
	return self
end

function Floe:_at(p: Vector3): Vector3
	return (self.frame * C(p)).Position
end

function Floe:_opens(i: number, now: number)
	local ctx, Stage, one = self.ctx, self.ctx.Stage, self.eggs[i]
	local at = self:_at(one.at.Position + Vector3.new(0, 7, 0))
	Eggs.open[i] = true
	one.open, one.p, one.yaw = now, one.at.Position, math.rad(Eggs.List[i].turn)
	one.egg:PivotTo(self.frame * AWAY)
	one.crack:PivotTo(self.frame * AWAY)
	one.shell:PivotTo(self.frame * one.at * C(0, 0.6, 0))
	one.lamp.Brightness = 0
	table.insert(self.line, one)
	self.cave.lit = now
	Stage.Sound:Play("pop", { at = at, pitch = 1.2 })
	Stage.Sound:Play(if i == 4 then "bell" elseif i == 2 then "poof" else "squeak", { at = at, pitch = 1.3 })
	Stage.Fx:Burst("feathers", at, { size = 2.5, ground = self.frame.Y })
	Stage.Fx:Burst("sparkle", at, { size = 2 })
	-- She sat on it: up she goes, a little.
	ctx:Get("Mount"):Fling(34)
	task.spawn(function()
		ctx.Net:Request("Draw", { kind = "hatch" .. i })
	end)
	if #self.line == MANY then
		self.all = now + 2.4
	end
end

function Floe:_warms(now: number, dt: number, at: Vector3, quick: number)
	local Stage = self.ctx.Stage
	local on = if self.ctx:Get("Mount"):Size() > 0
		then Eggs.on(at.X, at.Z, 4)
		elseif at.Y > 2 then Eggs.on(at.X, at.Z)
		else nil
	for i, one in self.eggs do
		if one.open then
			continue
		end
		local sits = on == i and quick < 6
		one.warm = clamp(one.warm + (if sits then dt / Eggs.WARM else -dt / 14), 0, 1)
		if one.warm >= 1 then
			self:_opens(i, now)
			continue
		end
		if sits and now > (one.tick or 0) then
			one.tick = now + 0.9 - 0.5 * one.warm
			Stage.Sound:Play(
				"squeak",
				{ at = self:_at(one.at.Position), pitch = 0.7 + one.warm, volume = 0.5 }
			)
			Stage.Fx:Burst("hearts", self:_at(one.at.Position + Vector3.new(0, 11, 0)), { size = 0.8 })
		end
		-- By itself it only turns over in its sleep.
		local alone = if (now + i * 2.3) % 7 < 0.7 then 0.05 * sin(now * 18) else 0
		local rocks = alone + one.warm * 0.13 * sin(now * (7 + 9 * one.warm))
		local place = self.frame * one.at * C(0, 0.6, 0) * A(rocks * 0.5, 0, rocks)
		one.egg:PivotTo(place)
		one.crack:PivotTo(if one.warm > 0.55 then place else self.frame * AWAY)
		one.lamp.Brightness = 2.4 * one.warm * (0.8 + 0.2 * sin(now * 6))
	end
end

-- One behind the other, along the way she went.
function Floe:_goes(now: number, dt: number, at: Vector3)
	local trail = self.trail
	local last = trail[1]
	if not last or (at.X - last.X) ^ 2 + (at.Z - last.Z) ^ 2 > 1.4 * 1.4 then
		table.insert(trail, 1, Vector3.new(at.X, 0, at.Z))
		trail[48] = nil
	end
	local up = self.all and now > self.all
	if up and not self.sat then
		self.sat = now
		for _, one in self.line do
			one.from = one.p
		end
		self.ctx.Stage.Sound:Voice(self.cave.row.line, "happy", { kg = 3000 })
	end
	-- The last one stays with her; the others have a chair.
	for n, one in self.line do
		if self.sat and n == MANY then
			if not self.pal then
				one.who:PivotTo(self.frame * AWAY)
				self.pal = Fellow.new(
					self.ctx,
					"hatch" .. (table.find(self.eggs, one) :: number),
					self.frame * C(one.p) * A(0, one.yaw, 0),
					now
				)
			end
			continue
		elseif self.sat then
			local u = clamp((now - self.sat - n * 0.35) / LEAP, 0, 1)
			local seat = self.seat * C(Eggs.SEATS[n])
			local p = (one.from :: Vector3):Lerp(seat.Position, u) + Vector3.new(0, 9 * sin(u * math.pi), 0)
			one.p = p
			if u == 1 and not one.there then
				one.there = true
				self.kick = now
				self.ctx.Stage.Sound:Play("bounce", { at = self:_at(p), pitch = 0.8 + n * 0.1 })
				if n == MANY - 1 then
					self.cave.lit = now
					self.ctx.Stage.Sound:Play("cheer", { at = self:_at(p) })
					self.ctx.Stage.Fx:Burst("hearts", self:_at(p + Vector3.new(0, 6, 0)), { size = 4 })
				end
			end
			one.who:PivotTo(
				self.frame
					* (if u == 1 then seat else C(p))
					* A(0, if u == 1 then 0 else math.pi, 0.08 * sin(now * 3 + n))
			)
			continue
		end
		local s = now - one.open
		local spot = trail[math.min(#trail, 2 + math.floor(n * GAP / 1.4))] or at
		local way = Vector3.new(spot.X - one.p.X, 0, spot.Z - one.p.Z)
		local far = way.Magnitude
		local pace = if s < 1 or far < 1.2 then 0 else math.min(52, far * 3.6)
		if pace > 0 then
			one.p += way.Unit * math.min(pace * dt, far)
			local want = math.atan2(way.X, way.Z)
			one.yaw += ((want - one.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 9)
		end
		one.p = Vector3.new(one.p.X, Eggs.height(one.p.X, one.p.Z), one.p.Z)
		local rise = if s < 1 then 7 * abs(sin(s * math.pi)) + 2 * (1 - s) else 0
		local walks = clamp(pace / 14, 0, 1)
		one.who:PivotTo(
			self.frame
				* C(one.p + Vector3.new(0, rise + 0.5 * walks * abs(sin(now * 12 + n)), 0))
				* A(0, one.yaw, 0)
				* A(0, 0, 0.2 * walks * sin(now * 12 + n) + 0.04 * sin(now * 2 + n)) -- it waddles
		)
	end
end

function Floe:Step(now: number, at: Vector3)
	local dt = clamp(now - (self.now or now), 0, 0.1)
	self.now = now
	local quick = if self.was and dt > 0 then ((at - self.was) * Vector3.new(1, 0, 1)).Magnitude / dt else 0
	self.was = at
	-- The chair: a breath of wind, and then five at once.
	local s = now - (self.kick or -99)
	self.rock = 0.02 * sin(now * 0.9)
		+ (if self.sat then 0.09 * sin(now * 2.2) else 0)
		+ 0.1 * math.exp(-s * 1.5) * sin(s * 6)
	self.seat = C(CHAIR.x, 0, CHAIR.z) * A(self.rock, 0, 0)
	self.chair:PivotTo(self.frame * self.seat)
	self:_warms(now, dt, at, quick)
	self:_goes(now, dt, at)
	if self.pal then
		self.pal:Follow(now, dt, self.frame * at, function(x, z)
			local p = self.frame:PointToObjectSpace(Vector3.new(x, 0, z))
			return self.frame.Y + Eggs.height(p.X, p.Z)
		end)
	end
	local hangs = self.frame
		* C(0, 48, 2)
		* A(0.03 * sin(now * 0.8), 0.2 * sin(now * 0.23), 0.04 * sin(now * 0.63))
		* C(0, -14, 0)
	self.lantern:PivotTo(hangs)
	self.flame:PivotTo(hangs * A(0.05 * sin(now * 7), 0, 0.05 * sin(now * 9)))
	self.sun.Brightness = 3.1 + 0.12 * sin(now * 7) + 0.08 * sin(now * 17) + (if self.sat then 0.7 else 0)
	self.glow.Brightness = 0.8
end

function Floe:Destroy()
	table.clear(Eggs.open)
	if self.pal then
		self.pal:Destroy()
		self.pal = nil
	end
	for _, part in self.own do
		part:Destroy()
	end
	table.clear(self.own)
	table.clear(self.eggs)
	table.clear(self.line)
end

return Floe
