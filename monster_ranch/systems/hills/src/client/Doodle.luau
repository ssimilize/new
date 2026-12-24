--[[
	Doodle: one of the drawings that got up in Blot's Hollow (Kit/sketch: chick, bunny, whale, worm). As thin as a card, it goes after somebody.

		Doodle.new(ctx, kind, at, now) -> doodle     at = CFrame: lying there on the page; it stands up by itself
		doodle:Follow(now, dt, to, ground)           to = whoever it goes after, ground(x, z) -> y
		doodle:Jump(now, into, done?)                one leap into a picture (CFrame), where it stays; done() when it is there
		doodle:Step(now)                             for one that has jumped
		doodle:Away()                                it runs, as ink does
		doodle.at                                    where it is
]]

local Doodle = {}
Doodle.__index = Doodle

local C, A = CFrame.new, CFrame.Angles
local sin, clamp = math.sin, math.clamp
local BACK = { chick = 5, bunny = 6, whale = 10, worm = 9 } -- so far behind her
local LEAP = 1.1

function Doodle.new(ctx: any, kind: string, at: CFrame, now: number): any
	return setmetatable({
		ctx = ctx,
		kind = kind,
		thing = ctx.World.Kit:Put("sketch/" .. kind, at),
		at = at.Position,
		yaw = select(2, at:ToOrientation()),
		born = now,
		pace = 0,
	}, Doodle)
end

function Doodle:Follow(now: number, dt: number, to: Vector3, ground: (number, number) -> number)
	local way = (to - self.at) * Vector3.new(1, 0, 1)
	local far, back = way.Magnitude, BACK[self.kind]
	if far > 140 then -- she has flown: it is there already
		self.at, far = to - Vector3.new(back, 0, 0), 0
	end
	local want = if far > back then math.min(110, (far - back) * 3.2) else 0
	self.pace += (want - self.pace) * math.min(1, dt * 7)
	if far > 0.5 then
		self.at += way.Unit * math.min(self.pace * dt, far)
		-- It looks along its +x, and never quite straight ahead: from behind nothing would be left of it.
		local look = math.atan2(-way.Z, way.X) + 0.45 * sin(now * 1.1 + self.born)
		self.yaw += ((look - self.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 8)
	end
	self.at = Vector3.new(self.at.X, ground(self.at.X, self.at.Z), self.at.Z)
	local s = now - self.born
	local up = clamp(s / 0.7, 0, 1)
	local lies = (1 - up) ^ 2 * math.pi / 2 - (if up < 1 then 0.3 * sin(up * math.pi) else 0)
	local runs = clamp(self.pace / 14, 0, 1)
	local hop = runs * math.abs(sin(now * 9)) * 1.8
	local rock = if self.kind == "whale" then 0.1 * sin(now * 4) else runs * 0.16 * sin(now * 18)
	self.thing:PivotTo(
		C(self.at + Vector3.new(0, hop, 0)) * A(0, self.yaw, 0) * A(-lies, 0, rock + 0.03 * sin(now * 2.1))
	)
end

function Doodle:Jump(now: number, into: CFrame, done: (() -> ())?)
	self.from, self.into, self.leapt, self.done = C(self.at) * A(0, self.yaw, 0), into, now, done
end

function Doodle:Step(now: number)
	local t = clamp((now - self.leapt) / LEAP, 0, 1)
	local at = self.from:Lerp(self.into, t * t * (3 - 2 * t))
	at += Vector3.new(0, 14 * sin(t * math.pi), 0)
	self.at = at.Position
	if t == 1 then
		at *= C(0, 0.5 * math.abs(sin(now * 2.2 + self.born)), 0) * A(0, 0, 0.05 * sin(now * 2.2 + self.born))
		if self.done then
			self.done()
			self.done = nil
		end
	end
	self.thing:PivotTo(at)
end

function Doodle:Away()
	if self.thing then
		self.ctx.Stage.Fx:Burst("splash", self.at + Vector3.new(0, 1, 0), { size = 2.5, ground = self.at.Y })
		self.ctx.Stage.Sound:Play("splash", { at = self.at })
		self:Destroy()
	end
end

function Doodle:Destroy()
	if self.thing then
		self.ctx.World.Kit:Drop(self.thing)
		self.thing = nil
	end
end

return Doodle
