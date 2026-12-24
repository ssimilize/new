--[[
	Lamb: one of the clouds from Mizzle's Hollow (Kit/suds: lamb1..5) that goes after somebody and rains what it likes. The same words as Doodle.

		Lamb.new(ctx, kind, at, now) -> lamb       at = CFrame, front +z
		lamb:Follow(now, dt, to, ground)           to = whoever it goes after, ground(x, z) -> y
		lamb:Rain(now, ground)                     a little of it, when it is time; ground = how high it is under it
		lamb:Away()                                back into the sky
		Lamb.RAIN                                  kind -> what it rains
]]

local Wash = require(game:GetService("ReplicatedStorage").Systems.Hills.Wash)

local Lamb = { RAIN = {} :: { [string]: string } }
Lamb.__index = Lamb
for i, row in Wash.LAMBS do
	Lamb.RAIN["lamb" .. i] = row.rain
end

local C, A = CFrame.new, CFrame.Angles
local sin, clamp = math.sin, math.clamp
local SIZE, BACK, HIGH = 0.62, 6, 6.5

function Lamb.new(ctx: any, kind: string, at: CFrame, now: number): any
	return setmetatable({
		ctx = ctx,
		kind = kind,
		thing = ctx.World.Kit:Put("suds/" .. kind, at, { scale = SIZE }),
		at = at.Position,
		yaw = select(2, at:ToOrientation()),
		born = now,
		pace = 0,
		next = now + 1,
	}, Lamb)
end

function Lamb:Rain(now: number, ground: number)
	if now > self.next then
		self.next = now + 0.9 + 0.5 * math.abs(sin(now * 7))
		self.ctx.Stage.Fx:Burst(
			Lamb.RAIN[self.kind],
			self.at - Vector3.new(0, 0.5, 0),
			{ size = 0.8, ground = ground }
		)
	end
end

function Lamb:Follow(now: number, dt: number, to: Vector3, ground: (number, number) -> number)
	local way = (to - self.at) * Vector3.new(1, 0, 1)
	local far = way.Magnitude
	if far > 140 then -- she has flown: it is there already
		self.at, far = to - Vector3.new(BACK, 0, 0), 0
	end
	local want = if far > BACK then math.min(110, (far - BACK) * 3) else 0
	self.pace += (want - self.pace) * math.min(1, dt * 5)
	if far > 0.5 then
		self.at += way.Unit * math.min(self.pace * dt, far)
		local look = math.atan2(way.X, way.Z)
		self.yaw += ((look - self.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 6)
	end
	local low = ground(self.at.X, self.at.Z)
	-- It floats: up to its height at once, and softly after every step of the ground.
	local high = low + HIGH + 0.7 * sin(now * 2 + self.born)
	local y = self.at.Y + (high - self.at.Y) * math.min(1, dt * 5)
	self.at = Vector3.new(self.at.X, math.max(y, low + 1), self.at.Z)
	local lean = clamp(self.pace / 50, 0, 1)
	self.thing:PivotTo(
		C(self.at) * A(0, self.yaw, 0) * A(0.25 * lean, 0, 0.08 * sin(now * 3 + self.born) * (1 + lean))
	)
	self:Rain(now, low)
end

function Lamb:Away()
	if self.thing then
		self.ctx.Stage.Fx:Burst(Lamb.RAIN[self.kind], self.at, { size = 2.5, ground = self.at.Y - HIGH })
		self.ctx.Stage.Sound:Play("poof", { at = self.at })
		self:Destroy()
	end
end

function Lamb:Destroy()
	if self.thing then
		self.ctx.World.Kit:Drop(self.thing)
		self.thing = nil
	end
end

return Lamb
